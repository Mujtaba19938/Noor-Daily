import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:noor_daily/services/update_file.dart';
import 'package:noor_daily/services/updates.dart';

class GitHubUpdates implements Updates {
  static const _phone = MethodChannel('com.noordaily.app/phone');

  final _file = UpdateFile(() async => (await _phone.invokeMethod<String>('updatesFolder'))!);

  @override
  Future<String> installedVersion() async => (await _phone.invokeMethod<String>('version'))!;

  @override
  Future<Update?> find() async {
    final installed = await installedVersion();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final update = await _find(client, installed).timeout(const Duration(seconds: 20));
      // Once installed, its file only takes up space.
      if (update == null) await _file.clear();
      return update;
    } finally {
      client.close(force: true);
    }
  }

  static Future<Update?> _find(HttpClient client, String installed) async {
    final request = await client.getUrl(latestRelease);
    request.headers
      ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json')
      ..set(HttpHeaders.userAgentHeader, 'noor-daily');
    final response = await request.close();
    // Nothing has been published yet.
    if (response.statusCode == HttpStatus.notFound) return null;
    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('status ${response.statusCode}', uri: latestRelease);
    }
    final text = await response.transform(utf8.decoder).join();
    return updateIn(jsonDecode(text) as Map<String, Object?>, installed: installed);
  }

  @override
  Future<void> download(Update update, void Function(double share) onProgress) async {
    // The phone would pause the app soon after its screen goes dark.
    await _phone.invokeMethod<void>('keepScreenOn', true);
    try {
      await _file.fetch(update, onProgress);
    } finally {
      await _phone.invokeMethod<void>('keepScreenOn', false);
    }
  }

  @override
  void stop() => _file.stop();

  @override
  Future<void> install(Update update) async =>
      await _phone.invokeMethod('install', await _file.path(update));
}
