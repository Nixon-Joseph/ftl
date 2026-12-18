// 1.1 items mapped onto the same Feed and Item a 1.0 feed gives (FTL's
// Technical Architecture, "Mapping").

import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

const _hex = '6c31041268f471609c79f5f2dbcc38e4a4ab2f4d416109a4e09fcf50fd0f0062';

Future<FeedRootCheck> check(String root) => checkFeedRoot11((path) async {
  final file = File('test/fixtures/1.1/$root/$path');
  return file.existsSync() ? Uint8List.fromList(file.readAsBytesSync()) : null;
}, feedRoot: Uri.parse('https://example.com/feeds/$_hex'));

Feed feedOf(FeedRootCheck c) => readFeed11(
  manifest: c.manifest!,
  key: c.key!,
  entries: c.feeds['posts']!.entries,
);

void main() {
  test(
    "the spec's example as a Feed: details, key, items newest first",
    () async {
      final c = await check('spec/feeds/$_hex');
      final feed = feedOf(c);
      expect(feed.version, const AnsyblVersion(1, 1));
      expect(feed.title, 'Field Notes');
      expect(feed.homePageUrl, 'https://example.com');
      expect(feed.feedUrl, 'https://example.com/feeds/$_hex/feed.ansybl');
      expect(feed.author.name, 'A. Publisher');
      expect(feed.author.publicKey, c.key);
      expect(feed.notes, isEmpty, reason: feed.notes.join('\n'));
      // The typo is withdrawn by its tombstone; the tombstone is no item.
      expect(feed.items.map((i) => i.id), [
        'https://example.com/posts/reply',
        'https://example.com/posts/photo',
        'https://example.com/posts/chunks',
        'https://example.com/posts/hello',
      ]);
      final hello = feed.items.last;
      expect(hello.guid, '01KZ0V75M0XA7HCFDKGT194QJ4');
      expect(hello.title, 'Hello');
      expect(hello.tags, ['ansybl', 'meta']);
      final photo = feed.items[1];
      expect(photo.attachments.single.width, 1600);
      expect(feed.items.first.extensions, {'_client': 'make-example.js'});
      expect(feed.items.first.inReplyTo, 'https://other.example/posts/42');
    },
  );

  test('withdrawn and removed guids', () async {
    final spec = await check('spec/feeds/$_hex');
    expect(withdrawnGuids(spec.feeds['posts']!.entries), {
      '01KZTFRG00HBZBG8QM7NEWESF7',
    });
    final rewritten = await check('hard-redaction/2/$_hex');
    final removed = removedGuids(rewritten.feeds['posts']!.entries);
    expect(removed, {'01KZ959JJ0WJFVGTBM0NE9NCB0'});
    expect(
      feedOf(rewritten).items.map((i) => i.guid),
      isNot(contains('01KZ959JJ0WJFVGTBM0NE9NCB0')),
    );
  });

  test(
    "an item's own author key is display information, never noted missing",
    () {
      final read = readItem11({
        'guid': '01A',
        'prev': zeroHash,
        'id': 'https://example.com/p/1',
        'url': 'https://example.com/p/1',
        'date_published': '2026-08-02T09:00:00Z',
        'content_text': 'Hi',
        'author': {'name': 'Guest'},
        'signature': 'ed25519:x',
      }, 'x');
      expect(read.notes, isEmpty, reason: read.notes.join('\n'));
      expect(read.item!.author!.name, 'Guest');
      expect(read.item!.guid, '01A');
    },
  );

  test('one check per item, against the identity key', () async {
    final c = await check('spec/feeds/$_hex');
    final feed = feedOf(c);
    final checks = itemChecks11(feed, c.feeds['posts']!.entries, c.key!);
    expect(checks, hasLength(feed.items.length));
    for (final check in checks) {
      expect(check.status, SignatureStatus.valid);
      expect(check.key, c.key);
      expect(check.keyFromItem, isFalse);
    }
  });

  test("a changed entry's check doesn't match", () async {
    final c = await check('changed-entry/$_hex');
    final feed = feedOf(c);
    final checks = itemChecks11(feed, c.feeds['posts']!.entries, c.key!);
    expect(checks.map((c) => c.status), contains(SignatureStatus.mismatch));
  });
}
