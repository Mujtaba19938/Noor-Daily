import 'package:noor_daily/services/updates.dart';

class FakeUpdates implements Updates {
  Update? newest;
  bool offline = false;
  int checks = 0;
  final opened = <String>[];

  static final sample = (
    version: '1.3.0',
    megabytes: 295,
    link: Uri.parse('$downloads/v1.3.0/noor-daily-1.3.0.apk'),
  );

  @override
  Future<String> installedVersion() async => '1.2.0';

  @override
  Future<Update?> find() async {
    checks++;
    if (offline) throw StateError('offline');
    return newest;
  }

  @override
  Future<void> open(Update update) async => opened.add(update.version);
}
