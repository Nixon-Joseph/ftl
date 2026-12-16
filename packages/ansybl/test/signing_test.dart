import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

Map<String, Object?> item([Map<String, Object?> changes = const {}]) => {
  'id': 'https://example.com/p/1',
  'url': 'https://example.com/p/1',
  'date_published': '2026-12-16T10:00:00Z',
  'content_text': 'Hello',
  'signature': 'ed25519:x',
  ...changes,
};

Matcher get cannotBuild => throwsA(isA<SigningDataException>());

void main() {
  test('a plain item: id, url, date and content; never the signature', () {
    expect(itemSigningData10(item()), {
      'date_published': '2026-12-16T10:00:00Z',
      'id': 'https://example.com/p/1',
      'url': 'https://example.com/p/1',
      'content_text': 'Hello',
    });
  });

  test('every covered field, and nothing that is not covered', () {
    final data = itemSigningData10(
      item({
        'content_html': '<p>Hi</p>',
        'content_markdown': '*Hi*',
        'title': 'Title',
        'summary': 'Summary',
        'in_reply_to': 'https://example.com/p/0',
        'author': {
          'name': 'Bob',
          'public_key': 'ed25519:k',
          'url': 'https://bob.example',
          'avatar': 'https://bob.example/a.png',
          '_x': 1,
        },
        'attachments': [
          {
            'url': 'https://example.com/a.png',
            'mime_type': 'image/png',
            'size_in_bytes': 10,
            'alt_text': 'Alt',
            'title': 'not covered',
            'width': 1,
            'height': 1,
            'duration_in_seconds': 1,
            'blurhash': 'not covered',
            'data_uri': 'data:image/png;base64,AAAA',
            '_y': 2,
          },
        ],
        'uuid': 'not covered',
        'date_modified': '2026-12-17T00:00:00Z',
        'tags': ['not', 'covered'],
        'interactions': {
          'replies_count': 1,
          'likes_count': 1,
          'shares_count': 1,
        },
        '_posted_by': 'not covered',
      }),
    );
    expect(data, {
      'date_published': '2026-12-16T10:00:00Z',
      'id': 'https://example.com/p/1',
      'url': 'https://example.com/p/1',
      'author': {
        'name': 'Bob',
        'public_key': 'ed25519:k',
        'url': 'https://bob.example',
      },
      'content_text': 'Hello',
      'content_html': '<p>Hi</p>',
      'content_markdown': '*Hi*',
      'title': 'Title',
      'summary': 'Summary',
      'in_reply_to': 'https://example.com/p/0',
      'attachments': [
        {
          'url': 'https://example.com/a.png',
          'mime_type': 'image/png',
          'size_in_bytes': 10,
          'alt_text': 'Alt',
        },
      ],
    });
  });

  group('JavaScript truthiness', () {
    test('empty strings, null, false and 0 are left out', () {
      final data = itemSigningData10(
        item({
          'content_text': '',
          'content_markdown': 0,
          'title': null,
          'summary': false,
          'in_reply_to': '',
          'content_html': 'kept',
        }),
      );
      expect(
        data.keys,
        unorderedEquals(['date_published', 'id', 'url', 'content_html']),
      );
    });

    test('truthy non-strings are kept as they are', () {
      final data = itemSigningData10(item({'content_text': 5, 'title': true}));
      expect(data['content_text'], 5);
      expect(data['title'], true);
    });

    test("an attachment's size of 0 and empty alt text are left out", () {
      final data = itemSigningData10(
        item({
          'attachments': [
            {
              'url': 'https://e.com/a',
              'mime_type': 'image/png',
              'size_in_bytes': 0,
              'alt_text': '',
            },
          ],
        }),
      );
      expect(data['attachments'], [
        {'url': 'https://e.com/a', 'mime_type': 'image/png'},
      ]);
    });

    test('an author url that is empty is left out', () {
      final data = itemSigningData10(
        item({
          'author': {'name': 'B', 'public_key': 'k', 'url': ''},
        }),
      );
      expect(data['author'], {'name': 'B', 'public_key': 'k'});
    });

    test('an empty or falsy attachments value is left out', () {
      for (final empty in <Object?>[<Object?>[], null, '', 0, false]) {
        expect(
          itemSigningData10(item({'attachments': empty}))
              .containsKey('attachments'),
          isFalse,
          reason: '$empty',
        );
      }
    });

    test('a falsy author is no author', () {
      for (final none in <Object?>[null, '', 0, false]) {
        expect(
          itemSigningData10(item({'author': none})).containsKey('author'),
          isFalse,
          reason: '$none',
        );
      }
    });
  });

  group('where the reference code fails', () {
    test('id, url or date_published absent', () {
      for (final key in ['id', 'url', 'date_published']) {
        expect(
          () => itemSigningData10(item()..remove(key)),
          cannotBuild,
          reason: key,
        );
      }
    });

    test('present but null is a value, as in JavaScript', () {
      expect(itemSigningData10(item({'url': null}))['url'], isNull);
    });

    test("the item's author without a name or key, or not an object", () {
      expect(
        () => itemSigningData10(
          item({
            'author': {'public_key': 'k'},
          }),
        ),
        cannotBuild,
      );
      expect(
        () => itemSigningData10(
          item({
            'author': {'name': 'B'},
          }),
        ),
        cannotBuild,
      );
      expect(() => itemSigningData10(item({'author': 'Bob'})), cannotBuild);
      expect(
        () => itemSigningData10(item({'author': <String, Object?>{}})),
        cannotBuild,
      );
    });

    test(
      'attachments that are not a list, or an entry without url or type',
      () {
        expect(
          () => itemSigningData10(item({'attachments': 'a.png'})),
          cannotBuild,
        );
        expect(
          () => itemSigningData10(item({'attachments': <String, Object?>{}})),
          cannotBuild,
        );
        expect(
          () => itemSigningData10(
            item({
              'attachments': [null],
            }),
          ),
          cannotBuild,
        );
        expect(
          () => itemSigningData10(
            item({
              'attachments': [
                {'mime_type': 'image/png'},
              ],
            }),
          ),
          cannotBuild,
        );
        expect(
          () => itemSigningData10(
            item({
              'attachments': [
                {'url': 'https://e.com/a'},
              ],
            }),
          ),
          cannotBuild,
        );
      },
    );
  });
}
