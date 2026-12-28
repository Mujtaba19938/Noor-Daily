import 'package:noor_daily/domain/voice.dart';
import 'package:noor_daily/services/recordings.dart';

/// For the web preview, which only pretends to download.
class NoRecordings implements Recordings {
  final _files = <String>{};

  @override
  Future<Set<String>> stored() async => {..._files};

  @override
  Future<void> fetch(Clip clip) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _files.add(clip.file);
  }

  @override
  Future<String> path(Clip clip) async => clip.file;

  @override
  Future<void> delete(Iterable<Clip> clips) async => _files.removeAll(clips.map((c) => c.file));
}
