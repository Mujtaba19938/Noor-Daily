import 'dart:async';

import 'package:noor_daily/services/updates.dart';

class FakeUpdates implements Updates {
  Update? newest;
  bool offline = false;
  int checks = 0;
  final downloads = <String>[];
  final installed = <String>[];

  void Function(double share)? _tell;
  Completer<void>? _download;

  static final sample = (
    version: '1.3.0',
    bytes: 295000000,
    link: Uri.parse('$downloadFolder/v1.3.0/noor-daily-1.3.0.apk'),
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
  Future<void> download(Update update, void Function(double share) onProgress) {
    downloads.add(update.version);
    _tell = onProgress;
    return (_download = Completer()).future;
  }

  void progress(double share) => _tell!(share);
  void finish() => _download!.complete();
  void breakOff() => _download!.completeError(StateError('offline'));

  @override
  void stop() => breakOff();

  @override
  Future<void> install(Update update) async => installed.add(update.version);
}
