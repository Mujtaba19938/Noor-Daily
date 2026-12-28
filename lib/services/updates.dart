const _repository = 'Mujtaba19938/Noor-Daily';

/// The newest version that was published on GitHub.
final latestRelease = Uri.parse('https://api.github.com/repos/$_repository/releases/latest');

const downloadFolder = 'https://github.com/$_repository/releases/download';

/// A newer version of the app, and where to download it.
typedef Update = ({String version, int bytes, Uri link});

extension UpdateSize on Update {
  int get megabytes => (bytes / 1e6).round();
}

/// Finds, downloads and installs updates.
abstract interface class Updates {
  Future<String> installedVersion();

  /// The newest version if it isn't installed yet. Throws when offline.
  Future<Update?> find();

  /// Downloads the update into the app, or goes on with a download that broke
  /// off. Tells the share that is there, from 0 to 1. Throws when offline.
  Future<void> download(Update update, void Function(double share) onProgress);

  /// Ends the download, which then throws. What is there is kept.
  void stop();

  /// Lets Android ask whether to install the downloaded update.
  Future<void> install(Update update);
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
    if (!link.toString().startsWith('$downloadFolder/')) continue;
    return (version: tag.replaceFirst('v', ''), bytes: asset['size']! as int, link: link);
  }
  return null;
}
