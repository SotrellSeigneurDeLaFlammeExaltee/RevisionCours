import 'dart:convert';
import 'dart:io';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:revizz/features/content/data/content_pack_parser.dart';
import 'package:revizz/features/content/data/pack_updater.dart';
import 'package:revizz/features/content/domain/content_pack.dart';
import 'package:revizz/features/content/domain/pack_update.dart';

class MemoryCache implements PackCache {
  SignedPack? stored;

  @override
  Future<SignedPack?> read() async => stored;
  @override
  Future<void> write(SignedPack pack) async => stored = pack;
}

class FixedSource implements RemotePackSource {
  FixedSource(this.pack);

  final SignedPack? pack;

  @override
  Future<SignedPack?> fetch() async => pack;
}

String packJson(String version, {String type = 'true_false'}) => jsonEncode({
  'schemaVersion': 1,
  'version': version,
  'subjects': [
    {'id': 'A', 'name': 'A', 'color': '#112233'},
  ],
  'exercises': [
    {
      'id': '1',
      'type': 'true_false',
      'subject': 'A',
      'notion': 'n',
      'explanation': 'e',
      'statement': 's',
      'answer': true,
    },
    {
      'id': '2',
      'type': type,
      'subject': 'A',
      'notion': 'n',
      'explanation': 'e',
      'statement': 's',
      'answer': false,
    },
  ],
});

void main() {
  final parser = ContentPackParser(ExerciseRegistry.defaults());
  final bundled = parser.parse(packJson('2026-12-15'));
  late SimpleKeyPair keys;
  late String publicKey;

  setUpAll(() async {
    keys = await Ed25519().newKeyPair();
    publicKey = base64Encode((await keys.extractPublicKey()).bytes);
  });

  Future<SignedPack> sign(String json, [SimpleKeyPair? with_]) async {
    final body = utf8.encode(json);
    final sig = await Ed25519().sign(body, keyPair: with_ ?? keys);
    return SignedPack(body, sig.bytes);
  }

  PackUpdater updater(SignedPack? remote, MemoryCache cache) => PackUpdater(
    parser: parser,
    verifier: Ed25519PackVerifier(publicKey),
    cache: cache,
    source: FixedSource(remote),
  );

  test('a newer signed pack is accepted, cached, then loaded', () async {
    final cache = MemoryCache();
    final remote = await sign(packJson('2026-12-20'));
    final next = await updater(remote, cache).update(bundled);
    expect(next?.version, '2026-12-20');
    expect(cache.stored, isNotNull);
    final loaded = await updater(null, cache).load(bundled);
    expect(loaded.version, '2026-12-20');
  });

  test('a tampered pack is refused', () async {
    final cache = MemoryCache();
    final good = await sign(packJson('2026-12-20'));
    final body = [...good.body];
    body[body.length - 3] ^= 1;
    expect(
      await updater(SignedPack(body, good.signature), cache).update(bundled),
      isNull,
    );
    expect(cache.stored, isNull);
  });

  test('a pack signed with another key is refused', () async {
    final other = await Ed25519().newKeyPair();
    final remote = await sign(packJson('2026-12-20'), other);
    expect(await updater(remote, MemoryCache()).update(bundled), isNull);
  });

  test('an older or equal pack is ignored', () async {
    for (final v in ['2026-12-15', '2026-12-01']) {
      final remote = await sign(packJson(v));
      expect(await updater(remote, MemoryCache()).update(bundled), isNull);
    }
  });

  test('a signed pack that breaks the schema is refused', () async {
    final remote = await sign('{"schemaVersion":1,"version":"2026-12-20"}');
    expect(await updater(remote, MemoryCache()).update(bundled), isNull);
  });

  test('a corrupted cache falls back to the bundled pack', () async {
    final cache = MemoryCache()..stored = const SignedPack([1, 2], [3]);
    final ContentPack loaded = await updater(null, cache).load(bundled);
    expect(loaded.version, bundled.version);
  });

  test('unknown kinds of exercise are skipped, not fatal', () {
    final pack = parser.parse(packJson('2026-12-20', type: 'case_study'));
    expect(pack.exercises.map((e) => e.id), ['1']);
  });

  test('versions compare by date then revision', () {
    final v = PackVersion.parse;
    expect(v('2026-12-16.2').isNewerThan(v('2026-12-16')), isTrue);
    expect(v('2026-12-16.10').isNewerThan(v('2026-12-16.9')), isTrue);
    expect(v('2026-12-17').isNewerThan(v('2026-12-16.9')), isTrue);
    expect(() => v('v1'), throwsFormatException);
  });

  test('the committed signature matches the bundled pack', () async {
    final sig = File('content/pack.json.sig');
    if (!sig.existsSync()) return;
    final ok = await Ed25519PackVerifier().verify(
      SignedPack(
        File('content/pack.json').readAsBytesSync(),
        base64Decode(sig.readAsStringSync().trim()),
      ),
    );
    expect(ok, isTrue, reason: 'Relancer tool/sign_pack.py');
  });
}
