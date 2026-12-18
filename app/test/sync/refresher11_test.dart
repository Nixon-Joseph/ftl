// Following and refreshing Ansybl 1.1 feeds (F5), against the package's
// 1.1 test feeds: made by the spec's reference code, served as a host would.

import 'dart:convert';

import 'package:ansybl/ansybl.dart' hide Feed, Item;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/data/feed_store.dart';
import 'package:ftl/data/feed_writer.dart';
import 'package:ftl/data/item_store.dart';
import 'package:ftl/sync/loader.dart';
import 'package:ftl/sync/refresher.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../support/feed_host11.dart';

class World11 {
  World11({int history = 100}) {
    db = AppDatabase(NativeDatabase.memory());
    final client = MockClient((request) async {
      requests.add(request);
      if (moveFixture case final fixture?) return serveMove11(fixture, request);
      return serve11(dir, request) ?? http.Response('not found', 404);
    });
    final feeds = FeedClient(client: client, userAgent: 'test');
    loader = FeedLoader(
      feeds,
      readAndCheck: readAndCheck,
      run11: runHere11(feeds),
      history11: history,
      clock: () => now,
    );
    refresher = Refresher(
      db: db,
      loader: loader,
      appVersion: '0.11.0',
      clock: () => now,
    );
    writer = FeedWriter(db, clock: () => now);
  }

  late final AppDatabase db;
  late final FeedLoader loader;
  late final Refresher refresher;
  late final FeedWriter writer;
  DateTime now = DateTime.utc(2026, 12, 18, 12);
  final requests = <http.BaseRequest>[];

  /// The fixture folder served as the feed root.
  String dir = 'spec/feeds/$exampleHex';

  /// A move fixture served as two hosts, in place of [dir].
  String? moveFixture;

  /// Adds the feed at [address] as the add screen does: load, then store.
  Future<int> follow(Uri address) async {
    final outcome = await loader.load(address);
    expect(outcome, isA<Loaded11>());
    return writer.saveRead11(read: (outcome as Loaded11).read);
  }

  Future<Feed> feed([int id = 1]) =>
      (db.select(db.feeds)..where((f) => f.id.equals(id))).getSingle();

  /// Items as the lists show them: not removed by the publisher.
  Future<List<Item>> shown([int feedId = 1]) =>
      (db.select(db.items)
            ..where(
              (i) =>
                  i.feedId.equals(feedId) & i.removedByPublisher.equals(false),
            )
            ..orderBy([(i) => OrderingTerm(expression: i.itemId)]))
          .get();

  Future<FeedListEntry> listEntry() async =>
      (await FeedStore(db).watchFeedList(FeedSort.title).first).single;
}

List<String> ids(List<Item> items) => [for (final i in items) i.itemId];

void main() {
  late World11 w;
  setUp(() => w = World11());
  tearDown(() => w.db.close());

  test(
    'follows a 1.1 feed from its manifest URL: details, key, items',
    () async {
      final id = await w.follow(Uri.parse('$exampleRoot/feed.ansybl'));
      final feed = await w.feed(id);
      expect(feed.title, 'Field Notes');
      expect(feed.url, '$exampleRoot/feed.ansybl');
      expect(feed.versionText, 'https://ansybl.org/version/1.1');
      expect(feed.support, 'full');

      final keys = await (w.db.select(w.db.feedKeys)).get();
      expect(keys.single.status, KeyStatus.trusted);

      final items = await w.shown(id);
      // The typo is withdrawn by its tombstone; the tombstone is no item.
      expect(ids(items), [
        'https://example.com/posts/chunks',
        'https://example.com/posts/hello',
        'https://example.com/posts/photo',
        'https://example.com/posts/reply',
      ]);
      for (final item in items) {
        expect(item.guid, isNotNull);
        expect(item.signatureStatus, SignatureStatus.valid);
        expect(item.signedBy, keys.single.key);
        expect(item.keyFromItem, isFalse);
      }
      expect((await w.listEntry()).warnings(w.now), isEmpty);
    },
  );

  test('follows a 1.1 feed from its feed root, a folder (F1)', () async {
    final id = await w.follow(exampleRoot);
    expect((await w.feed(id)).url, '$exampleRoot/feed.ansybl');
  });

  test('a refresh with nothing new is one small request: a 304 (F5)', () async {
    final id = await w.follow(exampleRoot);
    w.requests.clear();
    w.now = w.now.add(const Duration(hours: 1));
    final result = await w.refresher.refresh(await w.feed(id));
    expect(result, RefreshResult.notModified);
    expect(
      [for (final r in w.requests) '${r.url}'],
      ['$exampleRoot/posts/head.ansybl'],
    );
  });

  test('new entries are fetched and stored unread', () async {
    w.dir = 'grows-in-open-chunk/1/$exampleHex';
    final id = await w.follow(exampleRoot);
    expect(await w.shown(id), hasLength(3));

    w.dir = 'grows-in-open-chunk/2/$exampleHex';
    w.requests.clear();
    w.now = w.now.add(const Duration(hours: 1));
    expect(await w.refresher.refresh(await w.feed(id)), RefreshResult.updated);
    final items = await w.shown(id);
    expect(ids(items), contains('https://example.com/posts/reply'));
    expect(items.singleWhere((i) => i.itemId.endsWith('/reply')).read, isFalse);
    // A small open chunk is fetched whole (CHUNK §8.2); a sealed one never
    // again.
    expect([
      for (final r in w.requests) '${r.url}',
    ], isNot(contains('$exampleRoot/posts/chunk/000000.ansybl')));
    expect((await w.listEntry()).warnings(w.now), isEmpty);
  });

  test('a hard redaction removes the item, not as tampering', () async {
    w.dir = 'hard-redaction/1/$exampleHex';
    final id = await w.follow(exampleRoot);
    // Starred, it leaves Starred with a note (F5).
    await (w.db.update(w.db.items)
          ..where((i) => i.itemId.equals('https://example.com/posts/chunks')))
        .write(const ItemsCompanion(starred: Value(true)));
    final store = ItemStore(w.db);
    expect(
      ids(await w.shown(id)),
      contains('https://example.com/posts/chunks'),
    );

    w.dir = 'hard-redaction/2/$exampleHex';
    w.now = w.now.add(const Duration(hours: 1));
    expect(await w.refresher.refresh(await w.feed(id)), RefreshResult.updated);
    expect(
      ids(await w.shown(id)),
      isNot(contains('https://example.com/posts/chunks')),
    );
    final removed = await (w.db.select(
      w.db.items,
    )..where((i) => i.removedByPublisher.equals(true))).get();
    expect(removed.single.contentText, isNull, reason: "FTL's copy is gone");
    expect(await store.watchRemovedStarred().first, 1);
    expect(await store.watchItems(starredOnly: true).first, isEmpty);

    // Read again from a copy that still holds it (an older chunk loaded
    // later, say), it stays removed.
    w.dir = 'hard-redaction/1/$exampleHex';
    await w.writer.saveRead11(
      feedId: id,
      read: (await w.loader.follow11(exampleRoot)) as SyncChecked,
    );
    expect(
      ids(await w.shown(id)),
      isNot(contains('https://example.com/posts/chunks')),
    );
    expect((await w.listEntry()).warnings(w.now), isEmpty);

    await store.dismissRemovedStarred();
    expect(await store.watchRemovedStarred().first, 0);
  });

  test(
    'a count going down warns on the whole feed; items are kept (D10)',
    () async {
      w.dir = 'rollback-seq/1/$exampleHex';
      final id = await w.follow(exampleRoot);
      final before = ids(await w.shown(id));

      w.dir = 'rollback-seq/2/$exampleHex';
      w.now = w.now.add(const Duration(hours: 1));
      await w.refresher.refresh(await w.feed(id));
      final entry = await w.listEntry();
      expect(entry.warnings(w.now), [FeedWarning.history]);
      expect(entry.problems.first.kind, 'regression');
      expect(ids(await w.shown(id)), before);

      final held = await w.db.select(w.db.syncStates).getSingle();
      final state = (jsonDecode(held.stateJson) as Map)['sync'] as Map;
      expect(
        (state['posts'] as Map)['seq'],
        isNot(0),
        reason: 'the state is not moved back with the feed',
      );
    },
  );

  test(
    "a changed entry doesn't match; the feed's chain is warned about",
    () async {
      w.dir = 'changed-entry/$exampleHex';
      final id = await w.follow(exampleRoot);
      final reply = (await w.shown(id))
          .singleWhere((i) => i.itemId.endsWith('/reply'));
      expect(reply.signatureStatus, SignatureStatus.mismatch);
      final entry = await w.listEntry();
      expect(entry.failedChecks, 1);
      expect(entry.warnings(w.now), contains(FeedWarning.failedChecks));
      expect(
        entry.problems.map((p) => p.kind),
        isNot(contains('signature')),
        reason: "the item's own label says so",
      );
    },
  );

  test('a 1.0 feed whose address now serves a manifest becomes 1.1', () async {
    final id = await w.db
        .into(w.db.feeds)
        .insert(
          FeedsCompanion.insert(
            url: '$exampleRoot/feed.ansybl',
            addedAt: w.now,
          ),
        );
    expect(await w.refresher.refresh(await w.feed(id)), RefreshResult.updated);
    expect(await w.db.select(w.db.syncStates).get(), hasLength(1));
    expect(await w.shown(id), hasLength(4));
  });

  group('Load older (F5)', () {
    late World11 w;
    setUp(() => w = World11(history: 1));
    tearDown(() => w.db.close());

    test(
      'reads the chunk before those held, once, then there is none',
      () async {
        final id = await w.follow(exampleRoot);
        // Only the open chunk: the reply (the typo is withdrawn).
        expect(ids(await w.shown(id)), ['https://example.com/posts/reply']);
        final store = ItemStore(w.db);
        expect(await store.watchOlderChunk(id).first, 0);

        final older = await w.refresher.loadOlder(id);
        expect(older, (added: 3, problem: null));
        expect(await w.shown(id), hasLength(4));
        expect(await store.watchOlderChunk(id).first, isNull);
        expect(await w.refresher.loadOlder(id), (added: 0, problem: null));
      },
    );

    test("an older chunk that doesn't check out stores nothing", () async {
      final id = await w.follow(exampleRoot);
      w.dir = 'dropped-entry/$exampleHex';
      final older = await w.refresher.loadOlder(id);
      expect(older.added, 0);
      expect(older.problem, contains("don't check out"));
      expect(await w.shown(id), hasLength(1));
      expect(await ItemStore(w.db).watchOlderChunk(id).first, 0);
    });
  });

  group('moves (CORE §9)', () {
    late World11 w;
    setUp(() => w = World11());
    tearDown(() => w.db.close());

    /// Follows [fixture]'s old root, then refreshes a day later, when the
    /// manifest is fetched again and its move is found.
    Future<(int, FeedListEntry)> moveAfterADay(String fixture) async {
      w.moveFixture = fixture;
      final id = await w.follow(exampleRoot);
      w.now = w.now.add(const Duration(hours: 25));
      expect(
        await w.refresher.refresh(await w.feed(id)),
        RefreshResult.updated,
      );
      return (id, await w.listEntry());
    }

    test('a move to the same identity is followed quietly', () async {
      final (id, entry) = await moveAfterADay('move');
      expect(
        (await w.feed(id)).url,
        'https://new.example/feeds/$exampleHex/feed.ansybl',
      );
      expect(entry.warnings(w.now), isEmpty);
      expect(await w.shown(id), isNotEmpty, reason: 'its items stay');
    });

    test('a rotation is followed, trusted, and shown to the person', () async {
      final (id, entry) = await moveAfterADay('rotation');
      expect((await w.feed(id)).url, isNot(contains(exampleHex)));
      expect(entry.warnings(w.now), [FeedWarning.rotated]);
      final keys = await w.db.select(w.db.feedKeys).get();
      expect(keys.map((k) => k.status).toSet(), {
        KeyStatus.retired,
        KeyStatus.trusted,
      });

      await w.writer.acknowledgeNotice11(feedId: id);
      expect((await w.listEntry()).warnings(w.now), isEmpty);
    });

    test("a move to a stranger isn't followed, and says why", () async {
      final (id, entry) = await moveAfterADay('move-to-stranger');
      expect((await w.feed(id)).url, '$exampleRoot/feed.ansybl');
      expect(entry.warnings(w.now), [FeedWarning.moveRefused]);
      expect(entry.notice?['reason'], isNotNull);
      final keys = await w.db.select(w.db.feedKeys).get();
      expect(keys.single.status, KeyStatus.trusted);
    });
  });
}
