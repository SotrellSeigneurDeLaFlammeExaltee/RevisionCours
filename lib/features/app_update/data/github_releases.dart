import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import '../domain/app_release.dart';

/// Reads the latest release of the public repository.
///
/// Only its version number is used, once validated: the download link is
/// built here and never taken from the answer. Android then refuses an APK
/// that is not signed with the same key as the installed app.
class GitHubReleases implements AppReleaseSource {
  GitHubReleases({http.Client? client}) : _client = client ?? http.Client();

  static const _repository = 'SotrellSeigneurDeLaFlammeExaltee/RevisionCours';
  static const _maxBytes = 512 * 1024;
  static const _timeout = Duration(seconds: 15);

  final http.Client _client;

  @override
  Future<AppVersion?> latest() async {
    try {
      final response = await _client
          .get(
            Uri.https('api.github.com', '/repos/$_repository/releases/latest'),
          )
          .timeout(_timeout);
      if (response.statusCode != 200) return null;
      if (response.bodyBytes.length > _maxBytes) return null;
      return switch (jsonDecode(response.body)) {
        {'tag_name': final String tag} => AppVersion.tryParse(tag),
        _ => null,
      };
    } on Object catch (e) {
      debugPrint('Dernière version inconnue : $e');
      return null;
    }
  }

  @override
  Uri downloadOf(AppVersion version) => Uri.https(
    'github.com',
    '/$_repository/releases/download/v$version/Revizz-v$version.apk',
  );
}

/// Hands the link to the browser of the phone.
class BrowserLinkOpener implements LinkOpener {
  const BrowserLinkOpener();

  @override
  Future<bool> open(Uri link) async {
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } on Object catch (e) {
      debugPrint('Lien non ouvert : $e');
      return false;
    }
  }
}
