import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/domain/voice.dart';
import 'package:noor_daily/services/stored_recordings.dart';

void main() {
  late Directory folder;
  late HttpServer server;
  late StoredRecordings recordings;
  final asked = <String?>[];
  var total = 10;
  var status = HttpStatus.ok;
  var cutOff = false;

  setUp(() async {
    asked.clear();
    total = 10;
    status = HttpStatus.ok;
    cutOff = false;
    folder = await Directory.systemTemp.createTemp('voice');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final range = request.headers.value(HttpHeaders.rangeHeader);
      asked.add(range);
      final response = request.response..statusCode = status;
      if (range != null && status == HttpStatus.ok) {
        response
          ..statusCode = HttpStatus.partialContent
          ..headers.set(HttpHeaders.contentRangeHeader, 'bytes 2-4/$total')
          ..add([2, 3, 4]);
      } else {
        response.add(cutOff ? [0, 1] : [for (var i = 0; i < 10; i++) i]);
      }
      await response.close();
    });
    recordings = StoredRecordings(() async => folder.path);
  });

  tearDown(() async {
    await server.close(force: true);
    await folder.delete(recursive: true);
  });

  Clip clip({ClipRange? range}) => Clip(
    url: Uri.parse('http://127.0.0.1:${server.port}/a.mp3'),
    file: 'a.mp3',
    bytes: range == null ? 10 : 3,
    range: range,
  );

  test('stores a whole recording', () async {
    expect(await recordings.stored(), isEmpty);
    await recordings.fetch(clip());
    expect(await recordings.stored(), {'a.mp3'});
    expect(await File(await recordings.path(clip())).readAsBytes(), hasLength(10));
  });

  test('downloads only the piece it needs', () async {
    final piece = clip(range: (first: 2, last: 4, total: 10));
    await recordings.fetch(piece);
    expect(asked, ['bytes=2-4']);
    expect(await File(await recordings.path(piece)).readAsBytes(), [2, 3, 4]);
  });

  test('refuses a piece of a recording that was replaced', () async {
    total = 11;
    await expectLater(
      recordings.fetch(clip(range: (first: 2, last: 4, total: 10))),
      throwsA(isA<HttpException>()),
    );
    expect(await recordings.stored(), isEmpty);
  });

  test('keeps nothing of a failed or incomplete download', () async {
    status = HttpStatus.notFound;
    await expectLater(recordings.fetch(clip()), throwsA(isA<HttpException>()));
    status = HttpStatus.ok;
    cutOff = true;
    await expectLater(recordings.fetch(clip()), throwsA(isA<HttpException>()));
    expect(await recordings.stored(), isEmpty);
    expect(folder.listSync(), isEmpty);
  });

  test('deletes recordings', () async {
    await recordings.fetch(clip());
    await recordings.delete([clip(), clip()]);
    expect(await recordings.stored(), isEmpty);
  });
}
