import 'dart:convert';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:cryptography/cryptography.dart' as c;
import 'package:test/test.dart';

/// Test-only keys: RFC 8032's published test seeds. Never use them for real.
const feedSeed =
    '9d61b19deffd5a60ba844af492ec2cc44449c5697b326919703bac031cae7f60';
const bobSeed =
    '4ccd089b28ff96da9db6c346ec114e0f5b8a319f35aba624da8cf6ed4fb8a6fb';
const mallorySeed =
    'c5aa8df43f9f837bedb7442f31dcb7b166d38535076f094b85ce3a2e0b4458f7';

Uint8List hex(String s) => Uint8List.fromList([
  for (var i = 0; i < s.length; i += 2)
    int.parse(s.substring(i, i + 2), radix: 16),
]);

final _ed = c.Ed25519();

Future<String> publicKeyOf(String seed) async {
  final pair = await _ed.newKeyPairFromSeed(hex(seed));
  return 'ed25519:${base64.encode((await pair.extractPublicKey()).bytes)}';
}

/// Signs [item] the way an Ansybl 1.0 publisher does.
Future<Map<String, Object?>> signed(
  Map<String, Object?> item,
  String seed,
) async {
  final pair = await _ed.newKeyPairFromSeed(hex(seed));
  final sig = await _ed.sign(
    canonicalJsonBytes(itemSigningData10(item)),
    keyPair: pair,
  );
  return {...item, 'signature': 'ed25519:${base64.encode(sig.bytes)}'};
}

Map<String, Object?> baseItem([Map<String, Object?> extra = const {}]) => {
  'id': 'https://example.com/p/1',
  'url': 'https://example.com/p/1',
  'date_published': '2026-12-16T10:00:00Z',
  'content_markdown': 'Hello **world**',
  'title': '',
  'tags': ['a'],
  'attachments': [
    {
      'url': 'https://example.com/a.png',
      'mime_type': 'image/png',
      'size_in_bytes': 0,
      'data_uri': 'data:image/png;base64,AAAA',
    },
  ],
  ...extra,
};

Future<Feed> feedOf(
  List<Map<String, Object?>> items, {
  String? feedKey,
}) async => parseFeed10({
  'version': 'https://ansybl.org/version/1.0',
  'title': 'T',
  'home_page_url': 'https://example.com/',
  'feed_url': 'https://example.com/feed.ansybl',
  'author': {
    'name': 'Ada',
    'public_key': feedKey ?? await publicKeyOf(feedSeed),
  },
  'items': items,
});

Future<ItemCheck> checkOne(
  Map<String, Object?> item, {
  String? feedKey,
}) async => (await checkFeed10(await feedOf([item], feedKey: feedKey))).single;

void main() {
  late String feedKey;
  late String bobKey;
  setUpAll(() async {
    feedKey = await publicKeyOf(feedSeed);
    bobKey = await publicKeyOf(bobSeed);
  });

  test('an item signed with the feed key is valid', () async {
    final check = await checkOne(await signed(baseItem(), feedSeed));
    expect(check.status, SignatureStatus.valid);
    expect(check.key, Ed25519PublicKey.parse(feedKey));
    expect(check.keyFromItem, isFalse);
    expect(check.problem, isNull);
  });

  test('a changed body no longer matches', () async {
    final item = await signed(baseItem(), feedSeed);
    item['content_markdown'] = 'Hello **world**!';
    expect((await checkOne(item)).status, SignatureStatus.mismatch);
  });

  test('a changed signed field no longer matches', () async {
    for (final change in <String, Object?>{
      'url': 'https://evil.example/p/1',
      'date_published': '2026-12-17T10:00:00Z',
      'title': 'Now with a title',
    }.entries) {
      final item = await signed(baseItem(), feedSeed);
      item[change.key] = change.value;
      expect(
        (await checkOne(item)).status,
        SignatureStatus.mismatch,
        reason: change.key,
      );
    }
  });

  test('changing fields the signature does not cover keeps it valid', () async {
    final item = await signed(baseItem(), feedSeed);
    item['tags'] = ['changed'];
    item['date_modified'] = '2027-01-01T00:00:00Z';
    item['_posted_by'] = 'someone else';
    item['interactions'] = {
      'replies_count': 99,
      'likes_count': 99,
      'shares_count': 99,
    };
    (item['attachments'] as List).first['data_uri'] =
        'data:image/png;base64,BBBB';
    expect((await checkOne(item)).status, SignatureStatus.valid);
  });

  test('signed with another key than the feed key: mismatch', () async {
    final check = await checkOne(await signed(baseItem(), mallorySeed));
    expect(check.status, SignatureStatus.mismatch);
  });

  test(
    'an item carrying its own author is checked against that key (D12)',
    () async {
      final item = await signed(
        baseItem({
          'author': {'name': 'Bob', 'public_key': bobKey},
        }),
        bobSeed,
      );
      final check = await checkOne(item);
      expect(check.status, SignatureStatus.valid);
      expect(check.key, Ed25519PublicKey.parse(bobKey));
      expect(check.keyFromItem, isTrue);
    },
  );

  test("an item's own author can't be swapped for the feed's", () async {
    final item = await signed(
      baseItem({
        'author': {'name': 'Bob', 'public_key': bobKey},
      }),
      bobSeed,
    );
    item['author'] = {'name': 'Bob', 'public_key': feedKey};
    expect((await checkOne(item)).status, SignatureStatus.mismatch);
  });

  group("couldn't be checked (malformed)", () {
    Future<void> expectMalformed(
      Map<String, Object?> item,
      String problem, {
      String? fk,
    }) async {
      final check = await checkOne(item, feedKey: fk);
      expect(check.status, SignatureStatus.malformed);
      expect(check.problem, contains(problem));
    }

    test('no signature', () async {
      await expectMalformed(baseItem(), 'no signature');
    });

    test('sloppy base64 in the signature', () async {
      final item = await signed(baseItem(), feedSeed);
      final text = item['signature']! as String;
      final b64 = text.substring('ed25519:'.length);
      item['signature'] = 'ed25519:${b64.replaceAll('=', '')}';
      await expectMalformed(item, 'base64');
      item['signature'] =
          'ed25519:${b64.replaceAll('+', '-').replaceAll('/', '_')}';
      if (item['signature'] != text) await expectMalformed(item, 'base64');
    });

    test('a signature without the prefix', () async {
      final item = await signed(baseItem(), feedSeed);
      item['signature'] = (item['signature']! as String).substring(
        'ed25519:'.length,
      );
      await expectMalformed(item, 'ed25519:');
    });

    test("the feed's key is malformed and the item has no author", () async {
      final item = await signed(baseItem(), feedSeed);
      await expectMalformed(item, "feed's public key", fk: 'ed25519:short');
    });

    test("the item's own author has no key, or a malformed one", () async {
      await expectMalformed(
        baseItem({
          'author': {'name': 'Bob'},
          'signature': 'ed25519:x',
        }),
        'no public key',
      );
      await expectMalformed(
        baseItem({
          'author': {'name': 'Bob', 'public_key': 'ed25519:AAAA'},
          'signature': 'ed25519:x',
        }),
        '32 bytes',
      );
    });

    test('signing data the reference code could not build', () async {
      final item = await signed(baseItem(), feedSeed);
      item['attachments'] = [
        {'mime_type': 'image/png'},
      ];
      await expectMalformed(item, 'Attachment 0');
    });

    test('a lone surrogate in a signed field', () async {
      final item = await signed(baseItem(), feedSeed);
      item['content_markdown'] = 'broken \ud800';
      await expectMalformed(item, 'surrogate');
    });
  });

  test('checks every item of a feed, in order', () async {
    final items = [
      await signed(
        baseItem({
          'id': 'https://example.com/p/3',
          'url': 'https://example.com/p/3',
        }),
        feedSeed,
      ),
      await signed(
        baseItem({
          'id': 'https://example.com/p/2',
          'url': 'https://example.com/p/2',
        }),
        mallorySeed,
      ),
      baseItem(),
    ];
    final checks = await checkFeed10(await feedOf(items));
    expect(checks.map((c) => c.status), [
      SignatureStatus.valid,
      SignatureStatus.mismatch,
      SignatureStatus.malformed,
    ]);
  });

  test('500 items are checked in reasonable time (F7)', () async {
    final template = await signed(baseItem(), feedSeed);
    final items = [
      for (var i = 0; i < 500; i++)
        {...template, 'id': 'https://example.com/p/$i'},
    ];
    final watch = Stopwatch()..start();
    final checks = await checkFeed10(await feedOf(items));
    watch.stop();
    // Only p/1 keeps the id the template was signed with.
    final valid = [
      for (final (i, c) in checks.indexed)
        if (c.status == SignatureStatus.valid) i,
    ];
    expect(valid, [1]);
    printOnFailure('500 checks took ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsed, lessThan(const Duration(seconds: 20)));
  });
}
