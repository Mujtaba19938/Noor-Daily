import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';

/// The bytes of a long recording, both ends included, and the size of the whole
/// recording: if that has changed, the places no longer hold.
typedef ClipRange = ({int first, int last, int total});

/// A recording on the web, or a piece of one, and the file it is kept in.
class Clip {
  const new({required this.url, required this.file, required this.bytes, this.range});

  final Uri url;
  final String file;
  final int bytes;
  final ClipRange? range;
}

/// Where people read the Urdu tarjumah and tafsir of each ayah aloud. Made by
/// tool/build_voice.py.
class UrduVoice {
  const new _(this._files, this._tafsir, this._tarjumah);

  factory fromJson(Map<String, Object?> json) {
    List<int> numbers(Object? list) => (list! as List).cast<int>();
    return UrduVoice._(
      [
        for (final file in (json['files']! as List).cast<List<Object?>>())
          (url: Uri.parse(file[0]! as String), size: file[1]! as int),
      ],
      {
        for (final MapEntry(:key, :value) in (json['tafsir']! as Map<String, Object?>).entries)
          int.parse(key): (value! as List).map(numbers).toList(),
      },
      {
        for (final MapEntry(:key, :value) in (json['tarjumah']! as Map<String, Object?>).entries)
          Tarjumah.values.byName(key): numbers(value),
      },
    );
  }

  static const _ayahs =
      'https://data2.dawateislami.net/static/images/main-website/quran-arabic-audios';
  static const _readers = {Tarjumah.irfan: 'U02', Tarjumah.iman: 'U01'};

  final List<({Uri url, int size})> _files;

  /// By surah, a row for each passage: its first and last ayah, and then the
  /// file, first byte and last byte of each piece.
  final Map<int, List<List<int>>> _tafsir;

  /// The size of each ayah's recording, or 0 without one.
  final Map<Tarjumah, List<int>> _tarjumah;

  static String _three(int number) => '$number'.padLeft(3, '0');
  static String _key(AyahRef place, int number) => '${_three(place.surah.id)}${_three(number)}';

  /// Null if it wasn't recorded.
  Clip? tarjumah(AyahRef place, Tarjumah tarjumah) {
    final bytes = _tarjumah[tarjumah]![place.position];
    if (bytes == 0) return null;
    final key = _key(place, place.number);
    return Clip(
      url: Uri.parse('$_ayahs/${_three(place.surah.id)}/${_readers[tarjumah]!}$key.mp3'),
      file: '${tarjumah.name}-$key.mp3',
      bytes: bytes,
    );
  }

  /// The passage that explains [place]; empty if it wasn't recorded.
  List<Clip> tafsir(AyahRef place) {
    for (final row in _tafsir[place.surah.id] ?? const <List<int>>[]) {
      if (place.number < row[0] || place.number > row[1]) continue;
      return [
        for (var i = 2; i < row.length; i += 3)
          Clip(
            url: _files[row[i]].url,
            file: 'tafsir-${_key(place, row[0])}-${i ~/ 3}.mp3',
            bytes: row[i + 2] - row[i + 1] + 1,
            range: (first: row[i + 1], last: row[i + 2], total: _files[row[i]].size),
          ),
      ];
    }
    return const [];
  }

  /// What has to be downloaded to listen to [places].
  List<Clip> needed(Iterable<AyahRef> places, Settings settings) {
    final clips = <String, Clip>{};
    void add(Clip clip) => clips.putIfAbsent(clip.file, () => clip);
    for (final place in places) {
      if (settings.tarjumahLanguage == Language.ur) {
        if (tarjumah(place, settings.tarjumah) case final clip?) add(clip);
      }
      if (settings.tafsirLanguage == Language.ur) tafsir(place).forEach(add);
    }
    return clips.values.toList();
  }
}
