import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:noor_daily/services/reminder_gateway.dart';
import 'package:timezone/data/latest_all.dart' as zones;
import 'package:timezone/timezone.dart' as tz;

/// The only file that uses the notification plugin.
class AndroidReminders implements ReminderGateway {
  new({required this.channelName});

  static const _channel = 'daily_reading';

  final String channelName;
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<void>.broadcast();
  late final Future<void> _ready = _start();

  AndroidFlutterLocalNotificationsPlugin get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!;

  Future<void> _start() async {
    zones.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
      ),
      onDidReceiveNotificationResponse: (_) => _taps.add(null),
    );
  }

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Future<bool> openedFromReminder() async {
    await _ready;
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false;
  }

  @override
  Future<List<WaitingReminder>> waiting() async {
    await _ready;
    final suffix = await _payloadSuffix();
    return [
      for (final request in await _plugin.pendingNotificationRequests())
        (
          id: request.id,
          at: _scheduledAt(request.payload ?? '', suffix),
          title: request.title ?? '',
          body: request.body ?? '',
        ),
    ];
  }

  @override
  Future<void> schedule(WaitingReminder reminder) async {
    await _ready;
    final suffix = await _payloadSuffix();
    final at = reminder.at;
    await _plugin.zonedSchedule(
      id: reminder.id,
      title: reminder.title,
      body: reminder.body,
      payload: '${at.toIso8601String()}$suffix',
      scheduledDate: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour, at.minute),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel,
          channelName,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
          styleInformation: BigTextStyleInformation(reminder.body),
        ),
      ),
      androidScheduleMode: await _exact()
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  @override
  Future<void> cancel(int id) async {
    await _ready;
    await _plugin.cancel(id: id);
  }

  @override
  Future<ReminderAccess> access() async {
    await _ready;
    if (!(await _android.areNotificationsEnabled() ?? false)) return ReminderAccess.blocked;
    return await _exact() ? ReminderAccess.ready : ReminderAccess.inexact;
  }

  @override
  Future<void> requestNotifications({bool orOpenSettings = false}) async {
    await _ready;
    final allowed = await _android.requestNotificationsPermission() ?? false;
    if (!allowed && orOpenSettings) await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> requestExactAlarms() async {
    await _ready;
    await _android.requestExactAlarmsPermission();
  }

  Future<bool> _exact() async => await _android.canScheduleExactNotifications() ?? false;

  /// A reminder keeps the time zone and precision it was made with. Storing
  /// both means that a change of either replaces it at the next sync.
  Future<String> _payloadSuffix() async {
    final zone = (await FlutterTimezone.getLocalTimezone()).identifier;
    tz.setLocalLocation(tz.getLocation(zone));
    return '|$zone|${await _exact()}';
  }

  static DateTime _scheduledAt(String payload, String suffix) {
    final time = payload.endsWith(suffix)
        ? DateTime.tryParse(payload.substring(0, payload.length - suffix.length))
        : null;
    return time ?? DateTime(0);
  }
}
