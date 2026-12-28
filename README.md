# Noor Daily

An Android app that reminds you every day to read three ayahs, with tarjumah
and tafsir, and one hadith. It can also read an ayah aloud. English and Urdu.
The texts and the recitation work offline. The internet is only used to look for
a newer version and to download the Urdu voice.

## Run and build

    flutter pub get
    flutter test
    flutter build apk --release --target-platform android-arm,android-arm64

A release needs `android/key.properties` and `android/noor-daily-release.jks`.
They are not in git. Without the same key, a new version can't be installed over
an older one.

## Publish a new version

1. Raise `version` in `pubspec.yaml`, for example from `1.2.0+3` to `1.2.1+4`.
   Both parts must go up.
2. Describe it at the top of `docs/changelog.md`.
3. Push to `main`.

GitHub then runs the tests, builds the signed app and publishes it under
Releases. Installed apps check that page when they are opened, and offer the
new version. The build needs two repository secrets: `SIGNING_KEY`, the
key file in base64, and `SIGNING_PASSWORD`.

## How it works

- `lib/domain`: the daily rule, streak and settings, in plain Dart.
- `lib/data`: reads the texts in `assets/content` and stores progress.
- `lib/services`: works out the next 30 days of reminders and keeps the phone's
  notifications equal to them. Only `android_reminders.dart` uses the plugin.
- `lib/features/listening`: plays an ayah, its tarjumah and its tafsir.
  `phone_narrator.dart` plays recordings, and uses the phone's voice for English;
  `domain/speech.dart` decides what that voice says and leaves out.
- `lib/features/voice`: downloads people's recordings of the Urdu tarjumah and
  tafsir. `domain/voice.dart` knows which belong to an ayah.
- `lib/features`: the screens. `lib/l10n`: the English and Urdu wording.

## The texts

`assets/content` is made by scripts and never edited by hand:

    python3 tool/fetch_dawateislami.py <cache>
    python3 tool/fetch_quran_com.py <cache>
    python3 tool/check_alignment.py <cache>
    python3 tool/build_content.py <cache>
    python3 tool/build_review.py

`build_content.py` also needs `<cache>/alquran_cloud/<surah>.json`, from
`https://api.alquran.cloud/v1/surah/<surah>/ur.kanzuliman`.

`tool/hadith_selection.json` lists the 365 hadith. The texts belong to their
publishers; the app's Sources page credits them. Ask Dawat-e-Islami for
permission before publishing the app.

## The recitation

`android/app/src/main/assets/recitation` holds 6,236 small recordings (about
250 MB). They are not in git. The release called `recitation` keeps them as a
zip for the builds. To make them anew, save
`https://everyayah.com/data/Alafasy_128kbps/000_versebyverse.zip` as
`<cache>/recitation/alafasy.zip`, then run

    python3 tool/build_recitation.py <cache>

A build without them works, but can't play the ayahs.

## The Urdu voice

The Urdu tarjumah and tafsir are read by people. These recordings stay on the
Dawat-e-Islami website, and the app downloads them from there. The tarjumah has
a file for each ayah. The tafsir has one or two long files for each surah, and
`assets/content/voice_ur.json` says which bytes of them belong to an ayah.

That list only has to be made again if the recordings or the tafsir texts change:

    python3 tool/list_tafsir_audio.py > tool/tafsir_audio.json

Push that, and the Voice workflow listens to all of it (191 hours, about two
hours on GitHub). It keeps the result as `heard.zip` in the release `voice`.
Unpack it into `heard/`, then:

    python3 tool/build_voice.py sizes heard/
    python3 tool/build_voice.py index heard/ assets/content/voice_ur.json

## Screenshots

All screens are in [docs/screenshots](docs/screenshots/README.md). To take them
again after a change:

```
flutter build web --release -t tool/preview.dart
node tool/screenshots.js shots
python3 tool/gallery.py shots docs/screenshots
```
