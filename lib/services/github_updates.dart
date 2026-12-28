import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:noor_daily/services/updates.dart';

class GitHubUpdates implements Updates {
  static const _phone = MethodChannel('com.noordaily.app/phone');

  @override
  Future<String> installedVersion() async => (await _phone.invokeMethod<String>('version'))!;

  @override
  Future<Update?> find() async {
    final installed = await installedVersion();
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      return await _find(client, installed).timeout(const Duration(seconds: 20));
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
  Future<void> open(Update update) => _phone.invokeMethod('openLink', '${update.link}');
}
