import 'dart:async';
import 'dart:convert';

import 'package:noor_daily/domain/progress.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps progress and settings on the phone, each as one JSON value.
class Store {
  new(this._prefs);

  static const _progress = 'progress';
  static const _settings = 'settings';

  final SharedPreferences _prefs;

  Progress readProgress() => _read(_progress, Progress.fromJson) ?? Progress.startingAt(ayah: 0);

  Settings readSettings() => _read(_settings, Settings.fromJson) ?? const Settings();

  Future<void> writeProgress(Progress value) => _write(_progress, value.toJson());

  Future<void> writeSettings(Settings value) => _write(_settings, value.toJson());

  T? _read<T>(String key, T Function(Map<String, Object?>) parse) {
    final text = _prefs.getString(key);
    if (text == null) return null;
    try {
      return parse(jsonDecode(text) as Map<String, Object?>);
    } on Object {
      // Unreadable: keep the original aside, so that it can still be recovered.
      unawaited(_prefs.setString('$key.damaged', text));
      return null;
    }
  }

  Future<void> _write(String key, Map<String, Object?> json) =>
      _prefs.setString(key, jsonEncode(json));
}
