import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../domain/content_pack.dart';
import '../domain/pack_update.dart';
import 'content_pack_parser.dart';

/// Public half of the pack signing key. The private half lives only in
/// the GitHub secret REVIZZ_PACK_SIGNING_KEY.
const packPublicKey = '+/lIAv17vi0YR2/nYkb2SpoI7RHfjnUZ9SfQvKlMYV4=';

class Ed25519PackVerifier implements PackVerifier {
  Ed25519PackVerifier([String publicKey = packPublicKey])
    : _key = SimplePublicKey(
        base64Decode(publicKey),
        type: KeyPairType.ed25519,
      );

  final SimplePublicKey _key;

  @override
  Future<bool> verify(SignedPack pack) async {
    if (pack.signature.length != 64) return false;
    return Ed25519().verify(
      pack.body,
      signature: Signature(pack.signature, publicKey: _key),
    );
  }
}

/// Downloads `content/pack.json` and its `.sig` from the public repository.
class GitHubPackSource implements RemotePackSource {
  GitHubPackSource({http.Client? client}) : _client = client ?? http.Client();

  static const _base =
      'https://raw.githubusercontent.com/'
      'SotrellSeigneurDeLaFlammeExaltee/RevisionCours/main/content/';
  static const _maxBytes = 5 * 1024 * 1024;
  static const _timeout = Duration(seconds: 20);

  final http.Client _client;

  Future<List<int>?> _get(String name) async {
    final response = await _client
        .get(Uri.parse('$_base$name'))
        .timeout(_timeout);
    if (response.statusCode != 200) return null;
    if (response.bodyBytes.length > _maxBytes) return null;
    return response.bodyBytes;
  }

  @override
  Future<SignedPack?> fetch() async {
    try {
      final sig = await _get('pack.json.sig');
      if (sig == null) return null;
      final body = await _get('pack.json');
      if (body == null) return null;
      return SignedPack(body, base64Decode(ascii.decode(sig).trim()));
    } on Object catch (e) {
      debugPrint('Pack distant injoignable : $e');
      return null;
    }
  }
}

/// Keeps the last accepted pack in the app's private folder.
class FilePackCache implements PackCache {
  Future<File> _file(String name) async =>
      File('${(await getApplicationSupportDirectory()).path}/$name');

  @override
  Future<SignedPack?> read() async {
    try {
      final body = await _file('pack.json');
      final sig = await _file('pack.json.sig');
      if (!await body.exists() || !await sig.exists()) return null;
      return SignedPack(await body.readAsBytes(), await sig.readAsBytes());
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(SignedPack pack) async {
    await (await _file('pack.json.sig')).writeAsBytes(pack.signature);
    await (await _file('pack.json')).writeAsBytes(pack.body, flush: true);
  }
}

/// Chooses the newest trustworthy pack: bundled, cached or downloaded.
///
/// A pack is only used once its signature is valid AND it passes the
/// schema validation of [ContentPackParser], and only if it is newer.
class PackUpdater {
  PackUpdater({
    required this.parser,
    required this.verifier,
    required this.cache,
    required this.source,
  });

  final ContentPackParser parser;
  final PackVerifier verifier;
  final PackCache cache;
  final RemotePackSource source;

  Future<ContentPack?> _accept(SignedPack? signed, ContentPack current) async {
    if (signed == null || !await verifier.verify(signed)) return null;
    try {
      final pack = parser.parse(utf8.decode(signed.body));
      final newer = PackVersion.parse(pack.version)
          .isNewerThan(PackVersion.parse(current.version));
      return newer ? pack : null;
    } on Object catch (e) {
      debugPrint('Pack refusé : $e');
      return null;
    }
  }

  /// The bundled pack, or the cached one if it is valid and newer.
  Future<ContentPack> load(ContentPack bundled) async =>
      await _accept(await cache.read(), bundled) ?? bundled;

  /// Downloads a newer pack; returns it once cached, or null.
  Future<ContentPack?> update(ContentPack current) async {
    final signed = await source.fetch();
    final pack = await _accept(signed, current);
    if (pack != null) await cache.write(signed!);
    return pack;
  }
}
