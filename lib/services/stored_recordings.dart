import 'dart:io';

import 'package:noor_daily/domain/voice.dart';
import 'package:noor_daily/services/recordings.dart';

/// Recordings as files in one folder.
class StoredRecordings implements Recordings {
  new(this._findFolder);

  final Future<String> Function() _findFolder;
  Future<Directory>? _opened;
  final _client = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..idleTimeout = const Duration(seconds: 10);

  /// Unfinished downloads end with this.
  static const _part = '.part';

  Future<Directory> get _folder =>
      _opened ??= _findFolder().then((path) => Directory(path).create(recursive: true));

  @override
  Future<Set<String>> stored() async {
    final names = <String>{};
    await for (final entry in (await _folder).list()) {
      if (entry is! File) continue;
      if (entry.path.endsWith(_part)) {
        // Left behind when the app was closed.
        await entry.delete();
      } else {
        names.add(entry.uri.pathSegments.last);
      }
    }
    return names;
  }

  @override
  Future<String> path(Clip clip) async => '${(await _folder).path}/${clip.file}';

  @override
  Future<void> fetch(Clip clip) async {
    final target = await path(clip);
    final part = File('$target$_part');
    try {
      final request = await _client.getUrl(clip.url);
      request.headers.set(HttpHeaders.userAgentHeader, 'Mozilla/5.0 (Android)');
      final range = clip.range;
      if (range != null) {
        request.headers.set(HttpHeaders.rangeHeader, 'bytes=${range.first}-${range.last}');
      }
      final response = await request.close();
      final place = response.headers.value(HttpHeaders.contentRangeHeader);
      final right = range == null
          ? response.statusCode == HttpStatus.ok
          : response.statusCode == HttpStatus.partialContent &&
                (place?.endsWith('/${range.total}') ?? false);
      if (!right) {
        // Closes the connection, instead of loading what isn't wanted.
        await response.listen(null).cancel();
        throw HttpException('status ${response.statusCode}, $place', uri: clip.url);
      }
      await response.timeout(const Duration(seconds: 30)).pipe(part.openWrite());
      final length = await part.length();
      // A tarjumah that was recorded anew may have another size.
      final whole = range == null ? response.contentLength : clip.bytes;
      if (length == 0 || length != (whole < 0 ? clip.bytes : whole)) {
        throw HttpException('$length bytes', uri: clip.url);
      }
      await part.rename(target);
    } on Object {
      if (part.existsSync()) await part.delete();
      rethrow;
    }
  }

  @override
  Future<void> delete(Iterable<Clip> clips) async {
    for (final clip in clips) {
      final file = File(await path(clip));
      if (file.existsSync()) await file.delete();
    }
  }
}
