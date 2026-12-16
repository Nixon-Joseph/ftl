// Makes the Ansybl 1.0 test feeds in test/fixtures/1.0/ and their expected
// results in expected.json.
//
//   cd packages/ansybl && dart run tool/make_fixtures.dart
//
// Fixtures are kept for good (FTL decision D7): this tool adds new ones but
// refuses to change an existing fixture or its expected result. A fix adds a
// new fixture instead.
//
// The keys below are TEST-ONLY. Their seeds are published right here, so
// anything they sign proves nothing outside these tests.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:cryptography/cryptography.dart' as c;

final _ed = c.Ed25519();

/// A test-only key pair from a fixed seed.
final class TestKey {
  TestKey._(this.name, this._pair, this.publicKey);

  static Future<TestKey> fromSeed(String name, int first) async {
    final seed = Uint8List.fromList([
      for (var i = 0; i < 32; i++) (first + i) & 0xFF,
    ]);
    final pair = await _ed.newKeyPairFromSeed(seed);
    final pub = await pair.extractPublicKey();
    return TestKey._(name, pair, 'ed25519:${base64.encode(pub.bytes)}');
  }

  final String name;
  final c.SimpleKeyPair _pair;
  final String publicKey;

  /// [item] with a signature over its 1.0 signing data.
  Future<Map<String, Object?>> sign(Map<String, Object?> item) async {
    final sig = await _ed.sign(
      canonicalJsonBytes(itemSigningData10(item)),
      keyPair: _pair,
    );
    return {...item, 'signature': 'ed25519:${base64.encode(sig.bytes)}'};
  }
}

/// One expected item check.
typedef ItemExpect = ({String id, String status, bool keyFromItem});

ItemExpect valid(String id, {bool own = false}) =>
    (id: id, status: 'valid', keyFromItem: own);
ItemExpect mismatch(String id, {bool own = false}) =>
    (id: id, status: 'mismatch', keyFromItem: own);
ItemExpect malformed(String id, {bool own = false}) =>
    (id: id, status: 'malformed', keyFromItem: own);

final class Fixture {
  Fixture.read(
    this.name,
    this.description,
    this.document, {
    this.support = 'full',
    this.notePaths = const [],
    required this.items,
  }) : result = 'read',
       unreadableKind = null;

  Fixture.notSupported(this.name, this.description, this.document)
    : result = 'notSupported',
      support = 'none',
      notePaths = const [],
      items = const [],
      unreadableKind = null;

  Fixture.unreadable(
    this.name,
    this.description,
    this.document,
    this.unreadableKind,
  ) : result = 'unreadable',
      support = null,
      notePaths = const [],
      items = const [];

  final String name;
  final String description;

  /// A JSON value, or a String written as it is.
  final Object? document;
  final String result;
  final String? support;
  final String? unreadableKind;
  final List<String> notePaths;
  final List<ItemExpect> items;

  String get fileName => document is String ? '$name.txt' : '$name.ansybl';

  String get contents => document is String
      ? document! as String
      : '${const JsonEncoder.withIndent('  ').convert(document)}\n';

  Map<String, Object?> get expected => {
    'file': fileName,
    'description': description,
    'result': result,
    'support': ?support,
    'unreadableKind': ?unreadableKind,
    if (result == 'read') 'notePaths': [...notePaths]..sort(),
    if (result == 'read')
      'items': [
        for (final i in items)
          {'id': i.id, 'status': i.status, 'keyFromItem': i.keyFromItem},
      ],
  };
}

const _v10 = 'https://ansybl.org/version/1.0';
const _site = 'https://fixtures.example';

String id(int n) => '$_site/p/$n';

Map<String, Object?> feed(
  TestKey author,
  List<Map<String, Object?>> items, {
  Map<String, Object?> extra = const {},
}) => {
  'version': _v10,
  'title': 'FTL test feed',
  'home_page_url': '$_site/',
  'feed_url': '$_site/feed.ansybl',
  'description': 'A feed made by tool/make_fixtures.dart for tests',
  'icon': '$_site/icon.png',
  'language': 'en',
  'author': {
    'name': 'Ada Test',
    'public_key': author.publicKey,
    'url': '$_site/ada',
    'avatar': '$_site/ada.png',
  },
  'items': items,
  ...extra,
};

Map<String, Object?> textItem(int n, [Map<String, Object?> extra = const {}]) =>
    {
      'id': id(n),
      'url': id(n),
      'date_published': '2026-12-${10 + n}T09:00:00Z',
      'content_text': 'Item $n',
      ...extra,
    };

Future<List<Fixture>> fixtures() async {
  final ada = await TestKey.fromSeed('ada', 0x00);
  final bob = await TestKey.fromSeed('bob', 0x40);
  final mallory = await TestKey.fromSeed('mallory', 0x80);

  Future<List<Map<String, Object?>>> validItems() async => [
    await ada.sign({
      'id': id(3),
      'url': id(3),
      'title': 'Third: Markdown with an image',
      'summary': 'A post with every common field',
      'content_markdown': 'Hello **world**.\n\n- one\n- two\n',
      'date_published': '2026-12-13T09:00:00Z',
      'date_modified': '2026-12-13T10:00:00Z',
      'tags': ['gamedev', 'flutter'],
      'attachments': [
        {
          'url': '$_site/img/3.png',
          'mime_type': 'image/png',
          'title': 'Screenshot',
          'size_in_bytes': 48213,
          'width': 1280,
          'height': 720,
          'alt_text': 'A screenshot of the game',
        },
      ],
      'interactions': {
        'replies_count': 2,
        'likes_count': 7,
        'shares_count': 1,
        'replies_url': '${id(3)}/replies',
      },
    }),
    await ada.sign({
      'id': id(2),
      'url': id(2),
      'content_html': '<p>Second, in <em>HTML</em>.</p>',
      'date_published': '2026-12-12T09:00:00Z',
      'in_reply_to': id(1),
    }),
    await ada.sign(textItem(1)),
  ];

  final validChecks = [valid(id(3)), valid(id(2)), valid(id(1))];

  return [
    Fixture.read(
      'valid',
      'Three valid items signed with the feed key: Markdown with an attachment, HTML, and plain text',
      feed(ada, await validItems()),
      items: validChecks,
    ),

    Fixture.read(
      'changed-body',
      "The second item's HTML was changed after signing",
      feed(
        ada,
        (await validItems())
          ..[1]['content_html'] = '<p>Second, quietly changed.</p>',
      ),
      items: [valid(id(3)), mismatch(id(2)), valid(id(1))],
    ),

    Fixture.read(
      'changed-signed-fields',
      'Signed fields changed after signing: url, date_published, title, an attachment url, in_reply_to',
      feed(ada, [
        {
          ...await ada.sign(textItem(5)),
          'url': 'https://elsewhere.example/p/5',
        },
        {
          ...await ada.sign(textItem(4)),
          'date_published': '2026-12-31T00:00:00Z',
        },
        {
          ...await ada.sign(textItem(3, {'title': 'Before'})),
          'title': 'After',
        },
        await () async {
          final item = await ada.sign(
            textItem(2, {
              'attachments': [
                {'url': '$_site/a.png', 'mime_type': 'image/png'},
              ],
            }),
          );
          return {
            ...item,
            'attachments': [
              {
                'url': 'https://elsewhere.example/a.png',
                'mime_type': 'image/png',
              },
            ],
          };
        }(),
        {
          ...await ada.sign(textItem(1, {'in_reply_to': id(0)})),
          'in_reply_to': 'https://elsewhere.example/p/0',
        },
      ]),
      items: [
        mismatch(id(5)),
        mismatch(id(4)),
        mismatch(id(3)),
        mismatch(id(2)),
        mismatch(id(1)),
      ],
    ),

    Fixture.read(
      'changed-unsigned-fields',
      'Fields the signature does not cover changed after signing; every item still matches',
      await () async {
        final items = await validItems();
        items[0]
          ..['tags'] = ['changed']
          ..['date_modified'] = '2027-01-01T00:00:00Z'
          ..['uuid'] = '00000000-0000-4000-8000-000000000000'
          ..['interactions'] = {
            'replies_count': 999,
            'likes_count': 999,
            'shares_count': 999,
          }
          ..['_posted_by'] = 'someone else';
        final attachment =
            (items[0]['attachments']! as List).first as Map<String, Object?>;
        attachment
          ..['title'] = 'Changed'
          ..['width'] = 1
          ..['height'] = 1
          ..['blurhash'] = 'LEHV6nWB2yk8pyo0adR*.7kCMdnj'
          ..['data_uri'] = 'data:image/png;base64,iVBORw0KGgo=';
        return feed(
            ada,
            items,
            extra: {
              'title': 'Changed title',
              'description': 'Changed',
              'icon': '$_site/other.png',
            },
          )
          ..['author'] = {
            'name': 'Ada Test',
            'public_key': ada.publicKey,
            'avatar': '$_site/changed.png',
          };
      }(),
      items: validChecks,
    ),

    Fixture.read(
      'wrong-key',
      'Items signed with one key, in a feed that names another',
      feed(mallory, await validItems()),
      items: [mismatch(id(3)), mismatch(id(2)), mismatch(id(1))],
    ),

    Fixture.read(
      'item-own-key',
      "An aggregated feed: items carry their own author and key, checked against that key (D12)",
      feed(ada, [
        await bob.sign(
          textItem(4, {
            'author': {
              'name': 'Bob Test',
              'public_key': bob.publicKey,
              'url': 'https://bob.example/',
            },
          }),
        ),
        await mallory.sign(
          textItem(3, {
            'author': {'name': 'Bob Test', 'public_key': bob.publicKey},
          }),
        ),
        await ada.sign(
          textItem(2, {
            'author': {'name': 'Ada Test', 'public_key': ada.publicKey},
          }),
        ),
        await ada.sign(textItem(1)),
      ]),
      items: [
        valid(id(4), own: true),
        mismatch(id(3), own: true),
        valid(id(2), own: true),
        valid(id(1)),
      ],
    ),

    Fixture.read(
      'sloppy-base64',
      'Signatures and keys in forms Node accepts but the format does not: couldn\'t be checked, never a mismatch',
      await () async {
        String sigOf(Map<String, Object?> item) =>
            (item['signature']! as String).substring(8);
        // A signature containing '+' or '/', so its URL-safe form differs.
        var n = 0;
        Map<String, Object?> withSymbols;
        do {
          withSymbols = await ada.sign(
            textItem(5, {'content_text': 'Item 5, try $n'}),
          );
          n++;
        } while (!sigOf(withSymbols).contains(RegExp('[+/]')));
        final urlSafe = sigOf(withSymbols)
            .replaceAll('+', '-')
            .replaceAll('/', '_');

        final unpadded = await ada.sign(textItem(4));
        final broken = await ada.sign(textItem(3));
        final b = sigOf(broken);
        return feed(ada, [
          {...withSymbols, 'signature': 'ed25519:$urlSafe'},
          {
            ...unpadded,
            'signature': 'ed25519:${sigOf(unpadded).replaceAll('=', '')}',
          },
          {
            ...broken,
            'signature': 'ed25519:${b.substring(0, 40)}\n${b.substring(40)}',
          },
          await bob.sign(
            textItem(2, {
              'author': {
                'name': 'Bob Test',
                'public_key': bob.publicKey.substring(8),
              },
            }),
          ),
          await ada.sign(textItem(1)),
        ]);
      }(),
      notePaths: ['items[3].author.public_key'],
      items: [
        malformed(id(5)),
        malformed(id(4)),
        malformed(id(3)),
        malformed(id(2), own: true),
        valid(id(1)),
      ],
    ),

    Fixture.read(
      'data-uri',
      "Attachments with a data_uri, which the signature doesn't cover: swapping it keeps the item valid",
      feed(ada, [
        {
          ...await ada.sign(
            textItem(2, {
              'attachments': [
                {
                  'url': '$_site/img/2.png',
                  'mime_type': 'image/png',
                  'data_uri': 'data:image/png;base64,iVBORw0KGgo=',
                },
              ],
            }),
          ),
        }..update(
          'attachments',
          (a) => [
            {
              ...((a! as List).first as Map<String, Object?>),
              'data_uri': 'data:image/png;base64,R0lGODlhAQABAAAAACw=',
            },
          ],
        ),
        await ada.sign(
          textItem(1, {
            'attachments': [
              {
                'url': '$_site/img/1.png',
                'mime_type': 'image/png',
                'data_uri': 'data:image/png;base64,iVBORw0KGgo=',
              },
            ],
          }),
        ),
      ]),
      items: [valid(id(2)), valid(id(1))],
    ),

    Fixture.read(
      'extension-fields',
      'Extension fields (_name) at every level: kept, never noted, not signed',
      feed(
          ada,
          [
            await bob.sign(
              textItem(1, {
                '_posted_by': 'ada',
                'author': {
                  'name': 'Bob Test',
                  'public_key': bob.publicKey,
                  '_role': 'guest',
                },
                'attachments': [
                  {
                    'url': '$_site/a.png',
                    'mime_type': 'image/png',
                    '_source': 'camera',
                  },
                ],
                'interactions': {
                  'replies_count': 0,
                  'likes_count': 0,
                  'shares_count': 0,
                  '_boosts': 3,
                },
              }),
            ),
          ],
          extra: {
            '_generator': 'make_fixtures',
            '_theme': {'color': '#123456'},
          },
        )
        ..['author'] = {
          'name': 'Ada Test',
          'public_key': ada.publicKey,
          '_pronouns': 'she/her',
        },
      items: [valid(id(1), own: true)],
    ),

    Fixture.read(
      'js-truthiness',
      'Empty strings and zeros the reference leaves out of signing data (title "", size_in_bytes 0, '
          'alt_text "", author url ""). Signed by FTL\'s port; DevelGame snapshots cross-check it',
      feed(ada, [
        await ada.sign(textItem(3, {'title': '', 'summary': ''})),
        await ada.sign(
          textItem(2, {
            'attachments': [
              {
                'url': '$_site/a.png',
                'mime_type': 'image/png',
                'size_in_bytes': 0,
                'alt_text': '',
              },
            ],
          }),
        ),
        await bob.sign(
          textItem(1, {
            'author': {
              'name': 'Bob Test',
              'public_key': bob.publicKey,
              'url': '',
            },
          }),
        ),
      ]),
      notePaths: ['items[2].author.url'],
      items: [valid(id(3)), valid(id(2)), valid(id(1), own: true)],
    ),

    Fixture.read(
      'signing-data-incomplete',
      "Items the reference can't build signing data for: no date_published, an attachment without mime_type, "
          'no signature at all',
      feed(ada, [
        {...textItem(3), 'signature': 'ed25519:${base64.encode(Uint8List(64))}'}
          ..remove('date_published'),
        {
          ...textItem(2, {
            'attachments': [
              {'url': '$_site/a.png'},
            ],
          }),
          'signature': 'ed25519:${base64.encode(Uint8List(64))}',
        },
        textItem(1),
      ]),
      notePaths: [
        'items[0].date_published',
        'items[1].attachments[0].mime_type',
        'items[2]',
      ],
      items: [malformed(id(3)), malformed(id(2)), malformed(id(1))],
    ),

    Fixture.read(
      'feed-key-malformed',
      "The feed's key is malformed: items without their own author can't be checked; one with its own key can",
      feed(ada, [
        await bob.sign(
          textItem(2, {
            'author': {'name': 'Bob Test', 'public_key': bob.publicKey},
          }),
        ),
        await ada.sign(textItem(1)),
      ])..['author'] = {'name': 'Ada Test', 'public_key': 'ed25519:not-a-key'},
      notePaths: ['author.public_key'],
      items: [valid(id(2), own: true), malformed(id(1))],
    ),

    Fixture.read(
      'schema-breaks',
      "Small breaks of the schema: read anyway, with notes (F4). An item without an id and a repeated id are left out",
      feed(
        ada,
        [
          await ada.sign(textItem(4, {'url': 'http://fixtures.example/p/4'})),
          await ada.sign(
            textItem(3, {
              'tags': [for (var i = 0; i < 21; i++) 'tag$i'],
            }),
          ),
          {...textItem(9), 'signature': 'ed25519:x'}..remove('id'),
          await ada.sign(textItem(2, {'subtitle': 'not in the format'})),
          await ada.sign(textItem(3, {'content_text': 'Repeats id 3'})),
          await ada.sign(textItem(1)),
        ],
        extra: {
          'home_page_url': 'http://fixtures.example/',
          'title': 'T' * 201,
          'language': 'english',
          'subtitle': 'x',
        },
      ),
      notePaths: [
        'home_page_url',
        'title',
        'language',
        'subtitle',
        'items[0].url',
        'items[1].tags',
        'items[2]',
        'items[3].subtitle',
        'items[4]',
      ],
      items: [valid(id(4)), valid(id(3)), valid(id(2)), valid(id(1))],
    ),

    Fixture.read(
      'bare-version',
      'The version written as "1.0" instead of the URI: read fully, with a note',
      feed(ada, [await ada.sign(textItem(1))])..['version'] = '1.0',
      notePaths: ['version'],
      items: [valid(id(1))],
    ),

    Fixture.read(
      'version-1.2',
      'A newer 1.x in the 1.0 layout: read as 1.0, partially (D9)',
      feed(ada, [await ada.sign(textItem(2)), await ada.sign(textItem(1))])
        ..['version'] = 'https://ansybl.org/version/1.2'
        ..['_new_in_1_2'] = true,
      support: 'partial',
      items: [valid(id(2)), valid(id(1))],
    ),

    Fixture.notSupported(
      'version-2.0',
      'A new major version: listed, not read (D9)',
      feed(ada, [await ada.sign(textItem(1))])
        ..['version'] = 'https://ansybl.org/version/2.0',
    ),

    Fixture.unreadable(
      'no-items',
      'No items list: not an Ansybl document FTL can read',
      feed(ada, const [])..remove('items'),
      'notAnsybl',
    ),

    Fixture.unreadable(
      'no-author-key',
      "The feed's author has no public key (F4)",
      feed(ada, [await ada.sign(textItem(1))])
        ..['author'] = {'name': 'Ada Test'},
      'missingRequired',
    ),

    Fixture.unreadable(
      'web-page',
      'An HTML page instead of a feed (F1)',
      '<!DOCTYPE html>\n<html lang="en">\n<head><title>Fixtures</title>\n'
          '<link rel="alternate" type="application/ansybl+json" href="/feed.ansybl">\n'
          '</head>\n<body><p>Not a feed.</p></body>\n</html>\n',
      'webPage',
    ),
  ];
}

Future<void> main() async {
  final dir = Directory('test/fixtures/1.0');
  if (!File('pubspec.yaml').existsSync() ||
      !File('lib/ansybl.dart').existsSync()) {
    stderr.writeln('Run this from packages/ansybl.');
    exit(2);
  }
  dir.createSync(recursive: true);

  final expectedFile = File('${dir.path}/expected.json');
  final existing = expectedFile.existsSync()
      ? (jsonDecode(expectedFile.readAsStringSync()) as Map<String, Object?>)
      : <String, Object?>{};
  final expected = <String, Object?>{...existing};

  var added = 0;
  var problems = 0;
  for (final f in await fixtures()) {
    final file = File('${dir.path}/${f.fileName}');
    final entry = f.expected;
    if (file.existsSync()) {
      if (file.readAsStringSync() != f.contents) {
        stderr.writeln(
          '${f.fileName} exists and would change. Fixtures are kept for good (D7): add a new one.',
        );
        problems++;
      }
      if (!existing.containsKey(f.name)) {
        expected[f.name] = entry;
      } else if (jsonEncode(existing[f.name]) != jsonEncode(entry)) {
        stderr.writeln(
          'The expected result of ${f.name} would change. Fixtures are kept for good (D7).',
        );
        problems++;
      }
      continue;
    }
    file.writeAsStringSync(f.contents);
    expected[f.name] = entry;
    added++;
    stdout.writeln('added ${f.fileName}');
  }

  if (problems > 0) exit(1);
  final sorted = {
    for (final k in expected.keys.toList()..sort()) k: expected[k],
  };
  expectedFile.writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(sorted)}\n',
  );
  stdout.writeln('$added added, ${expected.length} in total.');
}
