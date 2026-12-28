const _repository = 'Mujtaba19938/Noor-Daily';

/// The newest version that was published on GitHub.
final latestRelease = Uri.parse('https://api.github.com/repos/$_repository/releases/latest');

const downloads = 'https://github.com/$_repository/releases/download';

/// A newer version of the app, and where to download it.
typedef Update = ({String version, int megabytes, Uri link});

/// Asks for updates, and opens the download.
abstract interface class Updates {
  Future<String> installedVersion();

  /// The newest version if it isn't installed yet. Throws when offline.
  Future<Update?> find();

  /// Leaves the download to the browser; Android then offers to install it.
  Future<void> open(Update update);
}

final _version = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)$');

bool isNewer(String version, {required String than}) {
  final (a, b) = (_version.firstMatch(version), _version.firstMatch(than));
  if (a == null || b == null) return false;
  for (var i = 1; i <= 3; i++) {
    final difference = int.parse(a[i]!) - int.parse(b[i]!);
    if (difference != 0) return difference > 0;
  }
  return false;
}

/// The update in GitHub's description of a release, if it has one.
Update? updateIn(Map<String, Object?> release, {required String installed}) {
  final tag = release['tag_name'];
  if (tag is! String || !isNewer(tag, than: installed)) return null;
  for (final asset in (release['assets']! as List).cast<Map<String, Object?>>()) {
    if (!(asset['name']! as String).endsWith('.apk')) continue;
    // Parsing also resolves any "..", so this can't lead out of the repository.
    final link = Uri.parse(asset['browser_download_url']! as String);
    if (!link.toString().startsWith('$downloads/')) continue;
    return (
      version: tag.replaceFirst('v', ''),
      megabytes: ((asset['size']! as int) / 1e6).round(),
      link: link,
    );
  }
  return null;
}
