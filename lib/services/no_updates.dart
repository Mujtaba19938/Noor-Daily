import 'package:noor_daily/services/updates.dart';

/// For the web preview, which is always current.
class NoUpdates implements Updates {
  @override
  Future<String> installedVersion() async => '1.2.0';

  @override
  Future<Update?> find() async => null;

  @override
  Future<void> download(Update update, void Function(double share) onProgress) async {}

  @override
  void stop() {}

  @override
  Future<void> install(Update update) async {}
}
