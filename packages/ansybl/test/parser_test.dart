import 'dart:convert';

import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

const feedKey = 'ed25519:11qYAYKxCrfVS/7TyWQHOg7hcvPapiMlrwIaaPcHURo=';
const otherKey = 'ed25519:PUAXw+hDiVqStwqnTRt+vJyYLM8uxJaMwM1V8Sr0Zgw=';
const sig =
    'ed25519:5VZDAMNgrHKQhuLMgG6CioSHfx6459l02HPgZSJJAVVfuIIVkKM7rMYeOXAc+bRr0lv18FlbviRlUUFDjnoQCw==';

/// A complete 1.0 feed using every field of the schema.
Map<String, Object?> fullFeed() => {
  'version': 'https://ansybl.org/version/1.0',
  'title': 'DevelGame',
  'home_page_url': 'https://example.com/',
  'feed_url': 'https://example.com/feed.ansybl',
  'description': 'Game development notes',
  'icon': 'https://example.com/icon.png',
  'language': 'en-US',
  'signature': 'ed25519:ignored',
  '_generator': 'test',
  'author': {
    'name': 'Ada',
    'public_key': feedKey,
    'url': 'https://example.com/ada',
    'avatar': 'https://example.com/ada.png',
    '_pronouns': 'she/her',
  },
  'items': [
    {
      'id': 'https://example.com/p/2',
      'uuid': '0b7e0c1e-1111-4a4a-8888-123456789abc',
      'url': 'https://example.com/p/2',
      'title': 'Second post',
      'summary': 'A summary',
      'content_text': 'Plain',
      'content_html': '<p>HTML</p>',
      'content_markdown': '**Markdown**',
      'date_published': '2026-12-16T10:00:00Z',
      'date_modified': '2026-12-16T11:30:00+01:00',
      'author': {'name': 'Bob', 'public_key': otherKey},
      'tags': ['gamedev', 'flutter_3', 'a-b'],
      'attachments': [
        {
          'url': 'https://example.com/a.png',
          'mime_type': 'image/png',
          'title': 'Screenshot',
          'size_in_bytes': 12345,
          'duration_in_seconds': 1.5,
          'width': 640,
          'height': 480,
          'alt_text': 'A screenshot',
          'blurhash': 'LEHV6nWB2yk8pyo0adR*.7kCMdnj',
          'data_uri': 'data:image/png;base64,iVBORw0KGgo=',
          '_x': 1,
        },
      ],
      'in_reply_to': 'https://example.com/p/1',
      'interactions': {
        'replies_count': 2,
        'likes_count': 5,
        'shares_count': 0,
        'replies_url': 'https://example.com/p/2/replies',
        'likes_url': 'https://example.com/p/2/likes',
        'shares_url': 'https://example.com/p/2/shares',
        '_y': true,
      },
      'signature': sig,
      '_posted_by': 'ada',
    },
    {
      'id': 'https://example.com/p/1',
      'url': 'https://example.com/p/1',
      'content_text': 'First',
      'date_published': '2026-12-15T09:00:00Z',
      'signature': sig,
    },
  ],
};

/// The smallest valid 1.0 feed.
Map<String, Object?> minimalFeed() => {
  'version': 'https://ansybl.org/version/1.0',
  'title': 'T',
  'home_page_url': 'https://example.com/',
  'feed_url': 'https://example.com/feed.ansybl',
  'author': {'name': 'Ada', 'public_key': feedKey},
  'items': <Object?>[],
};

Map<String, Object?> withItem(Map<String, Object?> item) =>
    minimalFeed()..['items'] = [item];

Map<String, Object?> validItem([Map<String, Object?> changes = const {}]) => {
  'id': 'https://example.com/p/1',
  'url': 'https://example.com/p/1',
  'content_text': 'Hello',
  'date_published': '2026-12-16T10:00:00Z',
  'signature': sig,
  ...changes,
};

List<String> notesOf(Feed feed) => feed.notes.map((n) => '$n').toList();

void main() {
  group('a complete feed', () {
    late Feed feed;
    setUp(() => feed = parseFeed10(fullFeed()));

    test('has no notes', () => expect(feed.notes, isEmpty));

    test('reads every feed field', () {
      expect(feed.version, const AnsyblVersion(1, 0));
      expect(feed.title, 'DevelGame');
      expect(feed.homePageUrl, 'https://example.com/');
      expect(feed.feedUrl, 'https://example.com/feed.ansybl');
      expect(feed.description, 'Game development notes');
      expect(feed.icon, 'https://example.com/icon.png');
      expect(feed.language, 'en-US');
      expect(feed.extensions, {'_generator': 'test'});
      expect(feed.author.name, 'Ada');
      expect(feed.author.publicKey, Ed25519PublicKey.parse(feedKey));
      expect(feed.author.publicKeyText, feedKey);
      expect(feed.author.url, 'https://example.com/ada');
      expect(feed.author.avatar, 'https://example.com/ada.png');
      expect(feed.author.extensions, {'_pronouns': 'she/her'});
    });

    test('reads every item field, in document order', () {
      expect(feed.items.map((i) => i.id), [
        'https://example.com/p/2',
        'https://example.com/p/1',
      ]);
      final item = feed.items.first;
      expect(item.uuid, '0b7e0c1e-1111-4a4a-8888-123456789abc');
      expect(item.url, 'https://example.com/p/2');
      expect(item.title, 'Second post');
      expect(item.summary, 'A summary');
      expect(item.contentText, 'Plain');
      expect(item.contentHtml, '<p>HTML</p>');
      expect(item.contentMarkdown, '**Markdown**');
      expect(item.datePublished, '2026-12-16T10:00:00Z');
      expect(item.published, DateTime.utc(2026, 12, 16, 10));
      expect(item.modified, DateTime.utc(2026, 12, 16, 10, 30));
      expect(item.author!.name, 'Bob');
      expect(item.author!.publicKey, Ed25519PublicKey.parse(otherKey));
      expect(item.tags, ['gamedev', 'flutter_3', 'a-b']);
      expect(item.inReplyTo, 'https://example.com/p/1');
      expect(item.signatureText, sig);
      expect(item.extensions, {'_posted_by': 'ada'});
      expect(item.raw, (fullFeed()['items'] as List).first);
    });

    test('reads attachments and interactions', () {
      final a = feed.items.first.attachments.single;
      expect(a.url, 'https://example.com/a.png');
      expect(a.mimeType, 'image/png');
      expect(a.title, 'Screenshot');
      expect(a.sizeInBytes, 12345);
      expect(a.durationInSeconds, 1.5);
      expect((a.width, a.height), (640, 480));
      expect(a.altText, 'A screenshot');
      expect(a.blurhash, 'LEHV6nWB2yk8pyo0adR*.7kCMdnj');
      expect(a.dataUri, 'data:image/png;base64,iVBORw0KGgo=');
      expect(a.extensions, {'_x': 1});

      final i = feed.items.first.interactions!;
      expect((i.repliesCount, i.likesCount, i.sharesCount), (2, 5, 0));
      expect(i.repliesUrl, 'https://example.com/p/2/replies');
      expect(i.likesUrl, 'https://example.com/p/2/likes');
      expect(i.sharesUrl, 'https://example.com/p/2/shares');
      expect(i.extensions, {'_y': true});
    });

    test('survives a JSON round trip', () {
      final again = parseFeed10(jsonDecode(jsonEncode(fullFeed())));
      expect(again.notes, isEmpty);
      expect(again.items.length, 2);
    });
  });

  group('small schema breaks are read, with notes (F4)', () {
    test('an http:// link', () {
      final feed = parseFeed10(
        minimalFeed()..['home_page_url'] = 'http://example.com/',
      );
      expect(feed.homePageUrl, 'http://example.com/');
      expect(notesOf(feed), ['home_page_url should be an https:// address']);
    });

    test('a title over 200 characters', () {
      final long = 'x' * 201;
      final feed = parseFeed10(minimalFeed()..['title'] = long);
      expect(feed.title, long);
      expect(notesOf(feed), ['title is longer than 200 characters']);
    });

    test('an unknown field without "_"', () {
      final feed = parseFeed10(minimalFeed()..['subtitle'] = 'x');
      expect(notesOf(feed), ["subtitle isn't part of the format"]);
    });

    test('missing required feed fields', () {
      final doc = minimalFeed()
        ..remove('title')
        ..remove('home_page_url')
        ..remove('feed_url')
        ..remove('version');
      final feed = parseFeed10(doc);
      expect(feed.title, '');
      expect(feed.version, isNull);
      expect(
        notesOf(feed),
        containsAll([
          'title is missing',
          'home_page_url is missing',
          'feed_url is missing',
          'version is missing',
        ]),
      );
    });

    test('versions: bare, unrecognised, not text', () {
      expect(notesOf(parseFeed10(minimalFeed()..['version'] = '1.0')), [
        'version should be written https://ansybl.org/version/1.0',
      ]);
      expect(notesOf(parseFeed10(minimalFeed()..['version'] = 'one')), [
        'version is not a version FTL recognises: "one"',
      ]);
      expect(notesOf(parseFeed10(minimalFeed()..['version'] = 1)), [
        'version should be text',
      ]);
    });

    test('wrong types are noted and dropped', () {
      final feed = parseFeed10(minimalFeed()..['description'] = 42);
      expect(feed.description, isNull);
      expect(notesOf(feed), ['description should be text']);
    });

    test('a language that is not "en" or "en-US" in form', () {
      expect(notesOf(parseFeed10(minimalFeed()..['language'] = 'english')), [
        'language should look like "en" or "en-US"',
      ]);
    });

    test("a malformed feed key: read, with a note and no key", () {
      final doc = minimalFeed()
        ..['author'] = {'name': 'Ada', 'public_key': 'ed25519:abc'};
      final feed = parseFeed10(doc);
      expect(feed.author.publicKey, isNull);
      expect(feed.author.publicKeyText, 'ed25519:abc');
      expect(
        notesOf(feed).single,
        startsWith('author.public_key is not a valid key'),
      );
    });

    test('extension fields are kept and never noted', () {
      final doc = minimalFeed()
        ..['_a'] = 1
        ..['items'] = [
          validItem({'_b': 2}),
        ];
      final feed = parseFeed10(doc);
      expect(feed.notes, isEmpty);
      expect(feed.items.single.extensions, {'_b': 2});
    });

    test('the feed-level signature is ignored without a note', () {
      final feed = parseFeed10(minimalFeed()..['signature'] = 'anything');
      expect(feed.notes, isEmpty);
    });
  });

  group('unreadable feeds (F4)', () {
    void unreadable(Object? doc, String why) {
      expect(
        () => parseFeed10(doc),
        throwsA(isA<UnreadableFeedException>()),
        reason: why,
      );
    }

    test('only these make a feed unreadable', () {
      unreadable('text', 'not an object');
      unreadable(minimalFeed()..remove('items'), 'no items');
      unreadable(minimalFeed()..['items'] = {}, 'items not a list');
      unreadable(minimalFeed()..remove('author'), 'no author');
      unreadable(minimalFeed()..['author'] = 'Ada', 'author not an object');
      unreadable(minimalFeed()..['author'] = {'name': 'Ada'}, 'no public key');
      unreadable(
        minimalFeed()..['author'] = {'name': 'Ada', 'public_key': 7},
        'key not text',
      );
    });
  });

  group('items', () {
    test('left out with a note: not an object, no id, a repeated id', () {
      final doc = minimalFeed()
        ..['items'] = [
          validItem(),
          'not an item',
          validItem({'id': null}),
          validItem({'id': ''}),
          validItem({'content_text': 'Again'}),
        ];
      final feed = parseFeed10(doc);
      expect(feed.items.single.contentText, 'Hello');
      expect(notesOf(feed), [
        "items[1] isn't an object and is left out",
        'items[2] has no id and is left out',
        'items[3] has no id and is left out',
        'items[4] repeats the id "https://example.com/p/1" and is left out',
      ]);
    });

    test('kept with a note: no content, no signature, bad dates, no url', () {
      final item = validItem()
        ..remove('content_text')
        ..remove('signature')
        ..remove('url')
        ..['date_published'] = 'yesterday';
      final feed = parseFeed10(withItem(item));
      expect(feed.items.single.signatureText, isNull);
      expect(feed.items.single.published, isNull);
      expect(
        notesOf(feed),
        containsAll([
          'items[0] has no content',
          'items[0] has no signature',
          'items[0].url is missing',
          'items[0].date_published is not a valid date',
        ]),
      );
    });

    test('empty content counts as no content', () {
      final feed = parseFeed10(
        withItem(validItem({'content_text': '', 'content_html': ''})),
      );
      expect(notesOf(feed), ['items[0] has no content']);
    });

    test('an id that is not an https address', () {
      final feed = parseFeed10(withItem(validItem({'id': 'urn:uuid:1'})));
      expect(feed.items.single.id, 'urn:uuid:1');
      expect(notesOf(feed), ['items[0].id should be an https:// address']);
    });

    test('tags: too many, bad characters, not text', () {
      final tags = [for (var i = 0; i < 21; i++) 't$i']
        ..[1] = 'has space'
        ..[2] = 'x' * 51;
      final feed = parseFeed10(
        withItem(
          validItem({
            'tags': [...tags, 5],
          }),
        ),
      );
      expect(feed.items.single.tags, hasLength(21));
      expect(notesOf(feed), [
        'items[0].tags has more than 20 tags',
        'items[0].tags[1] should be up to 50 letters, digits, "-" or "_"',
        'items[0].tags[2] should be up to 50 letters, digits, "-" or "_"',
        'items[0].tags[21] should be text',
      ]);
    });

    test(
      'attachments: not a list, an entry that is not an object, bad numbers',
      () {
        expect(
          notesOf(parseFeed10(withItem(validItem({'attachments': 'a.png'})))),
          ['items[0].attachments should be a list'],
        );
        final feed = parseFeed10(
          withItem(
            validItem({
              'attachments': [
                'a.png',
                {
                  'url': 'https://e.com/b',
                  'mime_type': 'image/png',
                  'size_in_bytes': -1,
                  'width': 1.5,
                },
              ],
            }),
          ),
        );
        final a = feed.items.single.attachments.single;
        expect(a.sizeInBytes, isNull);
        expect(a.width, isNull);
        expect(notesOf(feed), [
          "items[0].attachments[0] isn't an object and is left out",
          'items[0].attachments[1].size_in_bytes should be a whole number, 0 or more',
          'items[0].attachments[1].width should be a whole number, 0 or more',
        ]);
      },
    );

    test('a whole number written as 10.0 is read as 10', () {
      final feed = parseFeed10(
        withItem(
          validItem({
            'attachments': [
              {
                'url': 'https://e.com/b',
                'mime_type': 'image/png',
                'size_in_bytes': 10.0,
              },
            ],
          }),
        ),
      );
      expect(feed.items.single.attachments.single.sizeInBytes, 10);
      expect(feed.notes, isEmpty);
    });

    test('interactions: missing counts are noted', () {
      final feed = parseFeed10(
        withItem(
          validItem({
            'interactions': {'likes_count': 3},
          }),
        ),
      );
      expect(feed.items.single.interactions!.likesCount, 3);
      expect(notesOf(feed), [
        'items[0].interactions.replies_count is missing',
        'items[0].interactions.shares_count is missing',
      ]);
    });

    test("an item's own author that is not an object", () {
      final feed = parseFeed10(withItem(validItem({'author': 'Bob'})));
      expect(feed.items.single.author, isNull);
      expect(notesOf(feed), ['items[0].author should be an object']);
    });
  });

  group('readFeedDocument', () {
    test('reads a 1.0 feed', () {
      final result = readFeedDocument(jsonEncode(fullFeed()));
      expect(result, isA<FeedRead>());
      expect(result.version.support, Support.full);
      expect((result as FeedRead).feed.items, hasLength(2));
    });

    test('reads a newer 1.x partially', () {
      final result = readFeedDocument(
        jsonEncode(
          minimalFeed()..['version'] = 'https://ansybl.org/version/1.2',
        ),
      );
      expect(result, isA<FeedRead>());
      expect(result.version.support, Support.partial);
      expect(result.version.declared, const AnsyblVersion(1, 2));
    });

    test('does not read a new major version', () {
      expect(
        readFeedDocument(jsonEncode(minimalFeed()..['version'] = '2.0')),
        isA<FeedNotSupported>(),
      );
    });

    test('sends a 1.1 manifest to its feed root (Phase 6)', () {
      expect(
        readFeedDocument('{"type": "feed_manifest"}'),
        isA<FeedIsRoot11>(),
      );
      expect(
        readFeedDocument('{"type": "feed_manifest", "version": "2.0"}'),
        isA<FeedNotSupported>(),
      );
    });

    test('reports unreadable documents without throwing', () {
      for (final text in [
        '',
        'not json',
        '[]',
        '{"rss": "2.0"}',
        '{"version": "1.0", "items": []}',
      ]) {
        final result = readFeedDocument(text);
        expect(result, isA<FeedUnreadable>(), reason: text);
        expect((result as FeedUnreadable).reason, isNotEmpty);
      }
    });
  });
}
