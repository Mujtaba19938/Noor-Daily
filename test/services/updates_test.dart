import 'package:flutter_test/flutter_test.dart';
import 'package:noor_daily/services/updates.dart';

void main() {
  Map<String, Object?> release({String tag = 'v1.10.0', String? url, String name = 'app.apk'}) => {
    'tag_name': tag,
    'assets': [
      {'name': 'notes.txt', 'size': 1, 'browser_download_url': '$downloadFolder/x/notes.txt'},
      {
        'name': name,
        'size': 295333200,
        'browser_download_url': url ?? '$downloadFolder/$tag/app.apk',
      },
    ],
  };

  test('compares versions by number, not by letter', () {
    expect(isNewer('1.10.0', than: '1.9.3'), isTrue);
    expect(isNewer('1.2.0', than: '1.2.0'), isFalse);
    expect(isNewer('1.1.9', than: '1.2.0'), isFalse);
    expect(isNewer('2.0.0', than: '1.9.9'), isTrue);
  });

  test('finds a newer version and its app file', () {
    final update = updateIn(release(), installed: '1.9.0')!;
    expect(update.version, '1.10.0');
    expect(update.bytes, 295333200);
    expect(update.megabytes, 295);
    expect(update.link, Uri.parse('$downloadFolder/v1.10.0/app.apk'));
  });

  test('ignores the installed version and older ones', () {
    expect(updateIn(release(), installed: '1.10.0'), isNull);
    expect(updateIn(release(), installed: '1.11.0'), isNull);
  });

  test('ignores a release that has no app yet, or is no version', () {
    expect(updateIn(release(name: 'app.zip'), installed: '1.0.0'), isNull);
    expect(updateIn(release(tag: 'recitation'), installed: '1.0.0'), isNull);
  });

  test('never offers a file from another place', () {
    for (final url in [
      'https://example.com/app.apk',
      'http://github.com/Mujtaba19938/Noor-Daily/releases/download/v1.10.0/app.apk',
      'https://github.com/other/Noor-Daily/releases/download/v1.10.0/app.apk',
      '$downloadFolder/../../../../other/app.apk',
    ]) {
      expect(
        updateIn(release(url: url), installed: '1.0.0'),
        isNull,
        reason: url,
      );
    }
  });
}
