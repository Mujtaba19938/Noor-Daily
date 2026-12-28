import 'dart:async';
import 'dart:io';

import 'package:noor_daily/services/updates.dart';

/// The downloaded app of a newer version, in a folder of its own.
class UpdateFile {
  new(this._findFolder);

  final Future<String> Function() _findFolder;
  HttpClient? _client;
  Completer<Never>? _stopped;

  /// An unfinished download ends with this.
  static const _part = '.part';

  Future<String> path(Update update) async =>
      '${await _findFolder()}/noor-daily-${update.version}.apk';

  /// Returns the path of the complete file, or throws. A download that broke
  /// off is continued. Android itself refuses an app with another signature.
  Future<String> fetch(Update update, void Function(double share) onProgress) async {
    final target = File(await path(update));
    final part = File('${target.path}$_part');
    await target.parent.create(recursive: true);
    await for (final entry in target.parent.list()) {
      if (entry.path != target.path && entry.path != part.path) await entry.delete();
    }
    if (target.existsSync() && await target.length() == update.bytes) return target.path;

    final client = _client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    final stopped = _stopped = Completer();
    // It may be stopped while nothing waits for it.
    stopped.future.ignore();
    try {
      await _continue(client, update, part, onProgress, stopped.future);
      final length = await part.length();
      if (length > update.bytes) await part.delete();
      if (length != update.bytes) throw HttpException('$length bytes', uri: update.link);
      await part.rename(target.path);
      return target.path;
    } finally {
      _client = null;
      _stopped = null;
      client.close(force: true);
    }
  }

  static Future<void> _continue(
    HttpClient client,
    Update update,
    File part,
    void Function(double share) onProgress,
    Future<Never> stopped,
  ) async {
    var length = part.existsSync() ? await part.length() : 0;
    if (length == update.bytes) return;
    final request = await client.getUrl(update.link);
    request.headers.set(HttpHeaders.userAgentHeader, 'noor-daily');
    if (length > 0) request.headers.set(HttpHeaders.rangeHeader, 'bytes=$length-');
    final response = await request.close();
    final continued =
        response.statusCode == HttpStatus.partialContent &&
        (response.headers.value(HttpHeaders.contentRangeHeader)?.startsWith('bytes $length-') ??
            false);
    if (!continued && response.statusCode != HttpStatus.ok) {
      if (response.statusCode == HttpStatus.requestedRangeNotSatisfiable) await part.delete();
      throw HttpException('status ${response.statusCode}', uri: update.link);
    }
    if (!continued) length = 0;
    final file = await part.open(mode: continued ? FileMode.append : FileMode.write);
    final chunks = StreamIterator(response.timeout(const Duration(seconds: 30)));
    try {
      // Closing the client alone would leave this waiting.
      while (await Future.any([chunks.moveNext(), stopped])) {
        final bytes = chunks.current;
        await file.writeFrom(bytes);
        length += bytes.length;
        onProgress((length / update.bytes).clamp(0, 1).toDouble());
      }
    } finally {
      unawaited(chunks.cancel());
      await file.close();
    }
  }

  void stop() {
    _client?.close(force: true);
    final stopped = _stopped;
    if (stopped != null && !stopped.isCompleted) stopped.completeError(StateError('stopped'));
  }

  Future<void> clear() async {
    final folder = Directory(await _findFolder());
    if (folder.existsSync()) await folder.delete(recursive: true);
  }
}
