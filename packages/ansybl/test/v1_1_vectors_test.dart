// The 1.1 spec's test vectors (examples/1.1/test-vectors.json, D41), in the
// order the spec's implementer's guide gives: each must match byte for byte.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:cryptography/cryptography.dart' as c;
import 'package:test/test.dart';

Uint8List _hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

void main() {
  final v = jsonDecode(
    File('test/fixtures/1.1/spec/test-vectors.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final identity = v['identity']! as Map<String, Object?>;

  test('identity: seed, public key, fingerprint, feed root', () async {
    final pair = await c.Ed25519().newKeyPairFromSeed(
      _hex(identity['seed_hex']! as String),
    );
    final public = await pair.extractPublicKey();
    expect(public.bytes, _hex(identity['public_key_hex']! as String));
    final key = Ed25519PublicKey.parse(identity['public_key']! as String);
    expect(key.bytes, public.bytes);
    expect(key.fingerprint, identity['fingerprint']);
    expect(
      feedRootMatches(
        identity['feed_root']! as String,
        identity['fingerprint']! as String,
      ),
      isTrue,
    );
    expect(
      feedRootSegment(Uri.parse('${identity['feed_root']}/')),
      fingerprintHex(identity['fingerprint']! as String),
    );
  });

  test('blake3', () {
    for (final b in (v['blake3']! as List).cast<Map<String, Object?>>()) {
      expect(blake3Hash(utf8.encode(b['input_utf8']! as String)), b['hash']);
      expect(isHash(b['hash']), isTrue);
    }
  });

  test('canonicalization (RFC 8785)', () {
    for (final t
        in (v['canonicalization']! as List).cast<Map<String, Object?>>()) {
      expect(canonicalJson(jsonDecode(t['input']! as String)), t['canonical']);
    }
  });

  test('zero hash', () {
    expect(zeroHash, v['zero_hash']);
    expect(isHash(zeroHash), isTrue);
  });

  final key = Ed25519PublicKey.parse(identity['public_key']! as String);

  test(
    'chunk header: the exact string signed, the signature, the line',
    () async {
      final h = v['chunk_header']! as Map<String, Object?>;
      final object = h['object']! as Map<String, Object?>;
      expect(utf8.decode(signingBytes11(object)), h['signing_input']);
      expect(await verifyObject11(object, key), SignatureStatus.valid);
      expect(canonicalJson(object), h['line']);
    },
  );

  test('first entry: signing input, signature, line, line hash', () async {
    final e = v['first_entry']! as Map<String, Object?>;
    final unsigned = e['unsigned']! as Map<String, Object?>;
    final signed = {...unsigned, 'signature': e['signature']};
    expect(utf8.decode(signingBytes11(signed)), e['signing_input']);

    // Ed25519 is deterministic: signing again gives the same bytes.
    final pair = await c.Ed25519().newKeyPairFromSeed(
      _hex(identity['seed_hex']! as String),
    );
    final signature = await c.Ed25519().sign(
      signingBytes11(unsigned),
      keyPair: pair,
    );
    expect('ed25519:${base64.encode(signature.bytes)}', e['signature']);

    expect(await verifyObject11(signed, key), SignatureStatus.valid);
    expect(canonicalJson(signed), e['line']);
    expect(objectHash(signed), e['line_hash']);
  });

  test("second entry's prev is the first entry's line hash", () {
    final e = v['first_entry']! as Map<String, Object?>;
    expect(
      (v['second_entry_prev']! as Map<String, Object?>)['prev'],
      e['line_hash'],
    );
  });

  test('a changed object or a malformed signature is told apart', () async {
    final h = v['chunk_header']! as Map<String, Object?>;
    final object = h['object']! as Map<String, Object?>;
    expect(
      await verifyObject11({...object, 'seq': 1}, key),
      SignatureStatus.mismatch,
    );
    final unpadded = (object['signature']! as String).replaceAll('=', '');
    expect(
      await verifyObject11({...object, 'signature': unpadded}, key),
      SignatureStatus.malformed,
    );
    expect(
      await verifyObject11({...object}..remove('signature'), key),
      SignatureStatus.malformed,
    );
  });
}
