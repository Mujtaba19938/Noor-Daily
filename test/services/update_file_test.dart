import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/services/update_file.dart';
import 'package:noor_daily/services/updates.dart';

void main() {
  late Directory folder;
  late HttpServer server;
  late UpdateFile file;
  final app = [for (var i = 0; i < 100; i++) i];
  final asked = <String?>[];
  Completer<void>? hold;
  var sent = 100;
  var ranges = true;

  setUp(() async {
    asked.clear();
    hold = null;
    sent = 100;
    ranges = true;
    folder = await Directory.systemTemp.createTemp('update');
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final range = request.headers.value(HttpHeaders.rangeHeader);
      asked.add(range);
      final from = range == null || !ranges ? 0 : int.parse(range.split(RegExp('[=-]'))[1]);
      final response = request.response..bufferOutput = false;
      if (from > 0) {
        response
          ..statusCode = HttpStatus.partialContent
          ..headers.set(HttpHeaders.contentRangeHeader, 'bytes $from-99/100');
      }
      response.add(app.sublist(from, sent));
      await response.flush();
      await hold?.future;
      await response.close().catchError((_) {});
    });
    file = UpdateFile(() async => '${folder.path}/updates');
  });

  tearDown(() async {
    if (!(hold?.isCompleted ?? true)) hold!.complete();
    await server.close(force: true);
    await folder.delete(recursive: true);
  });

  Update update({String version = '1.4.0', int bytes = 100}) =>
      (version: version, bytes: bytes, link: Uri.parse('http://127.0.0.1:${server.port}/app.apk'));

  List<String> names() => [
    for (final entry in Directory('${folder.path}/updates').listSync()) entry.uri.pathSegments.last,
  ];

  test('downloads the app and tells how far it is', () async {
    final shares = <double>[];
    final path = await file.fetch(update(), shares.add);
    expect(File(path).readAsBytesSync(), app);
    expect(shares.last, 1);
    expect(names(), ['noor-daily-1.4.0.apk']);
  });

  test('goes on where a broken download ended', () async {
    sent = 40;
    await expectLater(file.fetch(update(), (_) {}), throwsA(anything));
    sent = 100;
    final path = await file.fetch(update(), (_) {});
    expect(asked, [null, 'bytes=40-']);
    expect(File(path).readAsBytesSync(), app);
  });

  test('starts again if the server sends the whole app anyway', () async {
    sent = 40;
    await expectLater(file.fetch(update(), (_) {}), throwsA(anything));
    sent = 100;
    ranges = false;
    expect(File(await file.fetch(update(), (_) {})).readAsBytesSync(), app);
  });

  test('does not download the same app twice', () async {
    await file.fetch(update(), (_) {});
    await file.fetch(update(), (_) {});
    expect(asked, hasLength(1));
  });

  test('never hands over a file of the wrong size', () async {
    await expectLater(file.fetch(update(bytes: 90), (_) {}), throwsA(anything));
    expect(names().where((name) => name.endsWith('.apk')), isEmpty);
    // What is too long can't be continued.
    expect(names(), isEmpty);
  });

  test('can be stopped, and keeps what is there', () async {
    sent = 40;
    hold = Completer();
    final begun = Completer<void>();
    final fetching = expectLater(
      file.fetch(update(), (_) => begun.isCompleted ? null : begun.complete()),
      throwsA(anything),
    );
    await begun.future;
    file.stop();
    await fetching;
    expect(names(), ['noor-daily-1.4.0.apk.part']);
  });

  test('removes files of other versions', () async {
    await file.fetch(update(), (_) {});
    await file.fetch(update(version: '1.5.0'), (_) {});
    expect(names(), ['noor-daily-1.5.0.apk']);
    await file.clear();
    expect(Directory('${folder.path}/updates').existsSync(), isFalse);
  });
}
