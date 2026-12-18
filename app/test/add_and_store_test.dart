import 'dart:io';

import 'package:ansybl/ansybl.dart' as a;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/data/feed_store.dart';
import 'package:ftl/data/feed_writer.dart';
import 'package:ftl/features/add/feed_address.dart';
import 'package:ftl/sync/loader.dart';
import 'package:ftl/trust/labels.dart';

void main() {
  group('parseFeedAddress (F1, D15)', () {
    Uri ok(String input) => (parseFeedAddress(input) as AddressOk).url;
    String refused(String input) =>
        (parseFeedAddress(input) as AddressRefused).message;

    test('https addresses are taken as they are, without a fragment', () {
      expect(
        ok(' https://a.example/f.ansybl#top '),
        Uri.parse('https://a.example/f.ansybl'),
      );
      expect(ok('HTTPS://a.example/f'), Uri.parse('https://a.example/f'));
    });

    test('without a scheme, https:// is assumed', () {
      expect(
        ok('a.example/feed.ansybl'),
        Uri.parse('https://a.example/feed.ansybl'),
      );
    });

    test('http:// is refused, saying why', () {
      expect(refused('http://a.example/f'), contains('only follows https://'));
    });

    test('other schemes, spaces, and empty input are refused', () {
      expect(refused('ftp://a.example/f'), contains('https://'));
      expect(refused('a b'), contains('spaces'));
      expect(refused('  '), 'Enter a feed address.');
      expect(refused('https://'), contains("doesn't look like"));
    });
  });

  group('firstAddressIn: shared text', () {
    test('a bare link', () {
      expect(firstAddressIn('https://a.example/f'), 'https://a.example/f');
    });

    test('a link inside text, without trailing punctuation', () {
      expect(
        firstAddressIn('My feed (https://a.example/f.ansybl).'),
        'https://a.example/f.ansybl',
      );
    });

    test('a single word may be an address without a scheme', () {
      expect(firstAddressIn(' a.example/f '), 'a.example/f');
      expect(firstAddressIn('just some words'), isNull);
      expect(firstAddressIn(''), isNull);
    });
  });

  group('labelFor (D12)', () {
    const key = 'ed25519:k';
    test('valid by a trusted key is verified; by another key, unknown', () {
      expect(
        labelFor(
          status: a.SignatureStatus.valid,
          signedBy: key,
          trustedKeys: {key},
        ),
        ItemLabel.verified,
      );
      expect(
        labelFor(
          status: a.SignatureStatus.valid,
          signedBy: 'ed25519:x',
          trustedKeys: {key},
        ),
        ItemLabel.unknownKey,
      );
    });

    test('mismatch and malformed', () {
      expect(
        labelFor(
          status: a.SignatureStatus.mismatch,
          signedBy: key,
          trustedKeys: {key},
        ),
        ItemLabel.mismatch,
      );
      expect(
        labelFor(
          status: a.SignatureStatus.malformed,
          signedBy: null,
          trustedKeys: {},
        ),
        ItemLabel.unchecked,
      );
    });
  });

  group('FeedStore', () {
    late AppDatabase db;
    late FeedStore store;
    late FeedWriter writer;
    final url = Uri.parse('https://fixtures.example/feed.ansybl');

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      store = FeedStore(db);
      writer = FeedWriter(db);
    });
    tearDown(() => db.close());

    Future<int> follow({int? feedId}) async {
      final checked = await readAndCheck(
        File('../packages/ansybl/test/fixtures/1.0/valid.ansybl')
            .readAsStringSync(),
      );
      final read = checked.result as a.FeedRead;
      return writer.saveRead(
        feedId: feedId,
        url: url,
        feed: read.feed,
        version: read.version,
        checks: checked.checks,
      );
    }

    test(
      'the list counts unread items and has no warnings for a good feed',
      () async {
        await follow();
        final list = await store.watchFeedList(FeedSort.newest).first;
        expect(list.single.unread, 3);
        expect(list.single.failedChecks, 0);
        expect(list.single.warnings(DateTime.now()), isEmpty);
      },
    );

    test('Unfollow without starred items deletes everything', () async {
      final id = await follow();
      await store.unfollow(id);
      expect(await db.select(db.feeds).get(), isEmpty);
      expect(await db.select(db.items).get(), isEmpty);
      expect(await db.select(db.feedKeys).get(), isEmpty);
    });

    test('Unfollow keeps starred items and the feed name; following again joins them up (D14)', () async {
      final id = await follow();
      final starred = (await db.select(db.items).get()).first;
      await (db.update(db.items)..where((i) => i.id.equals(starred.id))).write(
        const ItemsCompanion(starred: Value(true), read: Value(true)),
      );

      await store.unfollow(id);
      final kept = (await db.select(db.feeds).get()).single;
      expect(kept.followed, isFalse);
      expect(kept.title, 'FTL test feed');
      expect((await db.select(db.items).get()).single.id, starred.id);
      expect(await store.watchFeedList(FeedSort.newest).first, isEmpty);
      expect(
        (await db.select(db.feedKeys).get()).single.status,
        KeyStatus.trusted,
        reason: 'the starred item stays verified (D12)',
      );

      final found = await store.findByUrl([url]);
      expect(found?.id, id);
      await follow(feedId: found!.id);
      final items = await db.select(db.items).get();
      expect(items, hasLength(3));
      final again = items.singleWhere((i) => i.id == starred.id);
      expect(again.starred, isTrue);
      expect(again.read, isTrue, reason: 'its read state is kept too');
      expect((await db.select(db.feeds).get()).single.followed, isTrue);
    });

    test(
      'Trust the new key: the newest pending key becomes trusted (D16)',
      () async {
        final id = await follow();
        final now = DateTime.utc(2026, 12, 18);
        Future<void> pending(String key, DateTime seen) => db
            .into(db.feedKeys)
            .insert(
              FeedKeysCompanion.insert(
                feedId: id,
                key: key,
                status: KeyStatus.pending,
                firstSeenAt: seen,
                lastSeenAt: seen,
              ),
            );
        await pending('ed25519:older', now);
        await pending('ed25519:newer', now.add(const Duration(hours: 1)));
        final before = await store.keysOf(id);
        expect(before.pending, 'ed25519:newer');
        expect(before.trusted, startsWith('ed25519:A6EH'));
        expect(
          (await store.watchFeedList(FeedSort.newest).first).single.warnings(
            DateTime.now(),
          ),
          contains(FeedWarning.keyChanged),
        );

        await store.trustNewKey(id);
        final keys = {
          for (final k in await db.select(db.feedKeys).get()) k.key: k.status,
        };
        expect(keys['ed25519:newer'], KeyStatus.trusted);
        expect(keys['ed25519:older'], KeyStatus.retired);
        expect(keys[before.trusted], KeyStatus.retired);
        expect(
          (await store.watchFeedList(FeedSort.newest).first).single.warnings(
            DateTime.now(),
          ),
          isEmpty,
        );
      },
    );

    test('trusted keys of followed feeds', () async {
      await follow();
      final keys = await store.trustedKeysOfFollowedFeeds();
      expect(keys, hasLength(1));
      expect(keys.single, startsWith('ed25519:'));
    });

    test('failing for over a day is a warning; for less, not', () async {
      final id = await follow();
      await writer.saveFailure(feedId: id, error: 'network', message: 'down');
      final entry = (await store.watchFeedList(FeedSort.newest).first).single;
      final success = entry.feed.lastSuccessAt!;
      expect(entry.warnings(success.add(const Duration(hours: 23))), isEmpty);
      expect(entry.warnings(success.add(const Duration(hours: 25))), [
        FeedWarning.failing,
      ]);
    });
  });
}
