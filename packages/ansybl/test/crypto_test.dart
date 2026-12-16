import 'dart:convert';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:cryptography/cryptography.dart' as c;
import 'package:test/test.dart';

Uint8List hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

String prefixed(String hexBytes) => 'ed25519:${base64.encode(hex(hexBytes))}';

/// RFC 8032 section 7.1, tests 1 to 3.
const vectors = [
  (
    name: 'TEST 1 (empty message)',
    secret: '9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60',
    public: 'd75a980182b10ab7d54bfed3c964073a0ee172f3daa62325af021a68f707511a',
    message: '',
    signature:
        'e5564300c360ac729086e2cc806e828a84877f1eb8e5d974d873e06522490155'
        '5fb8821590a33bacc61e39701cf9b46bd25bf5f0595bbe24655141438e7a100b',
  ),
  (
    name: 'TEST 2 (1 byte)',
    secret: '4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb',
    public: '3d4017c3e843895a92b70aa74d1b7ebc9c982ccf2ec4968cc0cd55f12af4660c',
    message: '72',
    signature:
        '92a009a9f0d4cab8720e820b5f642540a2b27b5416503f8fb3762223ebdb69da'
        '085ac1e43e15996e458f3613d0f11d8c387b2eaeb4302aeeb00d291612bb0c00',
  ),
  (
    name: 'TEST 3 (2 bytes)',
    secret: 'c5aa8df43f9f837bedb7442f31dcb7b166d38535076f094b85ce3a2e0b4458f7',
    public: 'fc51cd8e6218a1a38da47ed00230f0580816ed13ba3303ac5deb911548908025',
    message: 'af82',
    signature:
        '6291d657deec24024827e69c3abe01a30ce548a284743a445e3680d7db5ac3ac'
        '18ff9b538d16f290ae67f760984dc6594a7c15e9716ed28dc027beceea1ec40a',
  ),
];

Matcher get malformed => throwsA(isA<MalformedValueException>());

void main() {
  group('Ed25519 verification against RFC 8032', () {
    for (final v in vectors) {
      final key = Ed25519PublicKey.parse(prefixed(v.public));
      final sig = Ed25519Signature.parse(prefixed(v.signature));
      final message = hex(v.message);

      test('${v.name}: valid signature verifies', () async {
        expect(await verifyEd25519(message, sig, key), isTrue);
      });

      test('${v.name}: changed message fails', () async {
        final changed = [...message, 0];
        expect(await verifyEd25519(changed, sig, key), isFalse);
      });

      test('${v.name}: changed signature fails', () async {
        final bytes = Uint8List.fromList(sig.bytes)..[10] ^= 1;
        final changed = Ed25519Signature.parse(
          'ed25519:${base64.encode(bytes)}',
        );
        expect(await verifyEd25519(message, changed, key), isFalse);
      });
    }

    test('another key fails', () async {
      final v = vectors[1];
      final otherKey = Ed25519PublicKey.parse(prefixed(vectors[2].public));
      final sig = Ed25519Signature.parse(prefixed(v.signature));
      expect(await verifyEd25519(hex(v.message), sig, otherKey), isFalse);
    });

    test('a key that is not a curve point fails without throwing', () async {
      final v = vectors[0];
      // y = 2 has no matching x on edwards25519, so this isn't a valid point.
      final notAPoint = Ed25519PublicKey.parse(
        'ed25519:${base64.encode(Uint8List(32)..[0] = 2)}',
      );
      final sig = Ed25519Signature.parse(prefixed(v.signature));
      expect(await verifyEd25519(hex(v.message), sig, notAPoint), isFalse);
    });

    test('signs and verifies canonical JSON end to end', () async {
      final keyPair = await c.Ed25519().newKeyPairFromSeed(
        hex(vectors[0].secret),
      );
      final publicKey = await keyPair.extractPublicKey();
      final data = {
        'url': 'https://example.com/1',
        'id': 'https://example.com/1',
      };
      final signed = await c.Ed25519().sign(
        canonicalJsonBytes(data),
        keyPair: keyPair,
      );

      final key = Ed25519PublicKey.parse(
        'ed25519:${base64.encode(publicKey.bytes)}',
      );
      final sig = Ed25519Signature.parse(
        'ed25519:${base64.encode(signed.bytes)}',
      );
      expect(key, Ed25519PublicKey.parse(prefixed(vectors[0].public)));
      expect(await verifyEd25519(canonicalJsonBytes(data), sig, key), isTrue);
      // Same data with its keys in another order: same canonical bytes.
      final reordered = {'id': data['id'], 'url': data['url']};
      expect(
        await verifyEd25519(canonicalJsonBytes(reordered), sig, key),
        isTrue,
      );
    });
  });

  group('parsing keys and signatures', () {
    final validKey = prefixed(vectors[0].public);

    test('a valid key parses and keeps its spelling', () {
      final key = Ed25519PublicKey.parse(validKey);
      expect(key.bytes, hex(vectors[0].public));
      expect(key.encoded, validKey);
      expect(key.toString(), validKey);
    });

    test('keys are equal by value', () {
      expect(
        Ed25519PublicKey.parse(validKey),
        Ed25519PublicKey.parse(validKey),
      );
      expect(
        {Ed25519PublicKey.parse(validKey)}
            .contains(Ed25519PublicKey.parse(validKey)),
        isTrue,
      );
      expect(
        Ed25519PublicKey.parse(validKey),
        isNot(Ed25519PublicKey.parse(prefixed(vectors[1].public))),
      );
    });

    test('the prefix is required, exactly', () {
      final body = validKey.substring('ed25519:'.length);
      for (final bad in [
        body,
        'Ed25519:$body',
        'x25519:$body',
        'ed25519 $body',
        'ed25519::$body',
      ]) {
        expect(() => Ed25519PublicKey.parse(bad), malformed, reason: bad);
      }
    });

    test('wrong lengths are malformed', () {
      expect(
        () => Ed25519PublicKey.parse('ed25519:${base64.encode(Uint8List(31))}'),
        malformed,
      );
      expect(
        () => Ed25519PublicKey.parse('ed25519:${base64.encode(Uint8List(33))}'),
        malformed,
      );
      expect(() => Ed25519PublicKey.parse('ed25519:'), malformed);
      expect(
        () => Ed25519Signature.parse('ed25519:${base64.encode(Uint8List(63))}'),
        malformed,
      );
      expect(
        () => Ed25519Signature.parse(validKey),
        malformed,
        reason: 'a key is not a signature',
      );
    });
  });

  group('strict base64', () {
    // 32 bytes whose base64 uses '+' and '/' as well as padding.
    final bytes = Uint8List.fromList([
      for (var i = 0; i < 32; i++) 0xFB - i * 3,
    ]);
    final good = base64.encode(bytes);

    test('standard base64 decodes', () {
      expect(good, contains('='));
      expect(good, anyOf(contains('+'), contains('/')));
      expect(decodeStrictBase64(good), bytes);
      expect(decodeStrictBase64(''), isEmpty);
    });

    test('sloppy forms that Node accepts are malformed', () {
      final sloppy = {
        'URL-safe alphabet': base64Url.encode(bytes),
        'missing padding': good.replaceAll('=', ''),
        'extra padding': '$good==',
        'leading space': ' $good',
        'trailing newline': '$good\n',
        'line break inside': '${good.substring(0, 20)}\n${good.substring(20)}',
        'invalid character': '${good.substring(0, 10)}*${good.substring(11)}',
        'padding in the middle': '${good.substring(0, 8)}=${good.substring(9)}',
      };
      expect(
        sloppy['URL-safe alphabet'],
        isNot(good),
        reason: 'test data must differ',
      );
      sloppy.forEach((what, text) {
        expect(() => decodeStrictBase64(text), malformed, reason: what);
      });
    });

    test('non-zero padding bits are malformed', () {
      // The last character before '=' carries two padding bits for 32 bytes.
      const alphabet =
          'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
      final i = good.indexOf('=') - 1;
      final changed = alphabet[alphabet.indexOf(good[i]) | 1];
      final text = '${good.substring(0, i)}$changed${good.substring(i + 1)}';
      expect(text, isNot(good));
      expect(() => decodeStrictBase64(text), malformed);
    });
  });
}
