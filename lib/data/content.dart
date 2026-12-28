import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noor_daily/data/models.dart';
import 'package:noor_daily/domain/settings.dart';
import 'package:noor_daily/domain/voice.dart';

/// Reads the texts stored inside the app.
class Content {
  new(this._bundle);

  static const _root = 'assets/content';

  final AssetBundle _bundle;

  // A set touches at most two surahs at a time; keep the latest few.
  final _surahs = <int, Future<List<Ayah>>>{};
  final _tafsirs = <(int, Language), Future<List<Tafsir?>>>{};

  Future<SurahIndex> surahs() => _load('$_root/surahs.json', _parseSurahs);

  Future<List<Hadith>> hadiths() => _load('$_root/hadith.json', _parseHadiths);

  /// Where the Urdu recordings are.
  Future<UrduVoice> voice() => _load('$_root/voice_ur.json', _parseVoice);

  Future<Ayah> ayah(AyahRef ref) async {
    final id = ref.surah.id;
    final ayahs = await _cached(_surahs, id, () => _load('$_root/quran/$id.json', _parseAyahs));
    return ayahs[ref.number - 1];
  }

  /// The tafsir of [ref], or null where the source has none.
  Future<Tafsir?> tafsir(AyahRef ref, Language language) async {
    final id = ref.surah.id;
    final tafsirs = await _cached(_tafsirs, (
      id,
      language,
    ), () => _load('$_root/tafsir_${language.name}/$id.json', _parseTafsirs));
    return tafsirs[ref.number - 1];
  }

  Future<T> _load<T>(String path, T Function(ByteData) parse) async =>
      await compute(parse, await _bundle.load(path));

  static Future<V> _cached<K, V>(Map<K, Future<V>> cache, K key, Future<V> Function() load) async {
    if (cache.length > 3 && !cache.containsKey(key)) cache.remove(cache.keys.first)?.ignore();
    try {
      return await (cache[key] ??= load());
    } on Object {
      // Let the next attempt read it again.
      cache.remove(key)?.ignore();
      rethrow;
    }
  }
}

// Parsing runs in another isolate, so these are top-level functions.
Object? _decode(ByteData data) =>
    jsonDecode(utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)));

List<Map<String, Object?>> _maps(Object? json) => (json! as List).cast<Map<String, Object?>>();

SurahIndex _parseSurahs(ByteData data) => SurahIndex.fromJson(_decode(data)! as List);

UrduVoice _parseVoice(ByteData data) => UrduVoice.fromJson(_decode(data)! as Map<String, Object?>);

List<Hadith> _parseHadiths(ByteData data) => [
  for (final json in _maps(_decode(data))) Hadith.fromJson(json),
];

List<Ayah> _parseAyahs(ByteData data) => [
  for (final json in _maps(_decode(data))) Ayah.fromJson(json),
];

List<Tafsir?> _parseTafsirs(ByteData data) {
  final json = _decode(data)! as Map<String, Object?>;
  final entries = [for (final entry in _maps(json['entries'])) Tafsir.fromJson(entry)];
  return [
    for (final index in (json['index']! as List).cast<int?>())
      if (index == null) null else entries[index],
  ];
}
