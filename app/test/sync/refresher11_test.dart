// Following and refreshing Ansybl 1.1 feeds (F5), against the package's
// 1.1 test feeds: made by the spec's reference code, served as a host would.

import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart' hide Feed, Item;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/data/feed_store.dart';
import 'package:ftl/data/feed_writer.dart';
import 'package:ftl/data/item_store.dart';
import 'package:ftl/sync/list_follower.dart';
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
      if (offline) throw http.ClientException('Failed host lookup');
      if (pages['${request.url}'] case final body?) {
        return http.Response.bytes(utf8.encode(body), 200);
      }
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
    lists = ListFollower(db: db, loader: loader, clock: () => now);
    refresher = Refresher(
      db: db,
      loader: loader,
      lists: lists,
      appVersion: '0.11.0',
      clock: () => now,
    );
    writer = FeedWriter(db, clock: () => now);
  }

  late final AppDatabase db;
  late final FeedLoader loader;
  late final Refresher refresher;
  late final FeedWriter writer;
  late final ListFollower lists;
  DateTime now = DateTime.utc(2026, 12, 18, 12);
  final requests = <http.BaseRequest>[];

  /// The fixture folder served as the feed root.
  String dir = 'spec/feeds/$exampleHex';

  /// A move fixture served as two hosts, in place of [dir].
  String? moveFixture;

  /// No connection: every request fails to connect (F10).
  bool offline = false;

  /// Other documents, by address.
  final pages = <String, String>{};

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

    test(
      'a 1.1 feed already followed is known by its fingerprint (F1)',
      () async {
        w.moveFixture = 'move';
        final outcome = await w.loader.load(exampleRoot) as Loaded11;
        final id = await w.writer.saveRead11(read: outcome.read);
        await w.refresher.moveAfterFollow(id, outcome.read);
        // Now at new.example; offered at its old address, it's the same feed.
        final again = await FeedStore(w.db).findByFingerprint('b3:$exampleHex');
        expect(again?.id, id);
        expect(
          await FeedStore(w.db).findByFingerprint('b3:${'0' * 64}'),
          isNull,
        );
      },
    );

    test('a move announced before following is checked right away', () async {
      w.moveFixture = 'move';
      final outcome = await w.loader.load(exampleRoot) as Loaded11;
      final id = await w.writer.saveRead11(read: outcome.read);
      await w.refresher.moveAfterFollow(id, outcome.read);
      expect(
        (await w.feed(id)).url,
        'https://new.example/feeds/$exampleHex/feed.ansybl',
      );
    });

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

  group('feed lists (D42)', () {
    late World11 w;
    setUp(() => w = World11());
    tearDown(() => w.db.close());

    const listUrl = 'https://example.com/l/3f9c2a.ansybl';
    final unlisted = File('$fixtures11/spec/unlisted-list.ansybl');

    Future<ListRead> readList() async {
      w.pages[listUrl] = unlisted.readAsStringSync();
      final outcome = await w.loader.load(Uri.parse(listUrl));
      expect(outcome, isA<LoadedList>());
      final read = (outcome as LoadedList).read;
      expect(read.check.problems, isEmpty);
      return read;
    }

    test('a list is read and checked against its publisher', () async {
      final read = await readList();
      expect(read.check.title, 'Timeline for one reader');
      expect(read.check.unlisted, isTrue);
      expect(read.check.sources, hasLength(3));
    });

    test('subscribing follows every source that checks out', () async {
      final listId = await w.lists.subscribe(await readList());
      final feeds = await w.db.select(w.db.feeds).get();
      // Only the example feed is served; the other two can't be read.
      expect(feeds.single.url, '$exampleRoot/feed.ansybl');
      expect(feeds.single.listId, listId);
      final list = await w.db.select(w.db.feedLists).getSingle();
      expect(list.url, listUrl);
      expect(
        (jsonDecode(list.problemsJson) as List).map((p) => (p as Map)['kind']),
        ['missing', 'missing'],
      );
      expect(await w.shown(feeds.single.id), hasLength(4));
    });

    test('a source serving another identity is skipped', () async {
      final read = await readList();
      // The example's feed root now serves another identity.
      w.dir = 'rotation/2/b4c8b8e5c8cabc0f976b506519b039ac247f8d2742cbdec94db2eebc1d96bf19';
      final source = read.check.sources.last;
      expect(await w.lists.followSource(source), SourceResult.notTheSource);
      expect(await w.db.select(w.db.feeds).get(), isEmpty);
    });

    test('following one source leaves it the person\'s own', () async {
      final read = await readList();
      expect(
        await w.lists.followSource(read.check.sources.last),
        SourceResult.followed,
      );
      expect((await w.db.select(w.db.feeds).getSingle()).listId, isNull);
      expect(
        await w.lists.followSource(read.check.sources.last),
        SourceResult.alreadyFollowed,
      );
    });

    test(
      'a source leaving the list is unfollowed; starred items stay',
      () async {
        await w.lists.subscribe(await readList());
        final feed = await w.db.select(w.db.feeds).getSingle();
        await (w.db.update(
              w.db.items,
            )..where((i) => i.itemId.equals('https://example.com/posts/hello')))
            .write(const ItemsCompanion(starred: Value(true)));

        // A day later the list no longer names the example feed. It's served
        // as written; its signature no longer matches, so first nothing
        // changes...
        final json = jsonDecode(unlisted.readAsStringSync()) as Map;
        (json['sources'] as List).removeLast();
        w.pages[listUrl] = jsonEncode(json);
        w.now = w.now.add(const Duration(days: 1, minutes: 1));
        await w.lists.refreshLists();
        expect((await w.feed(feed.id)).followed, isTrue);
        final list = await w.db.select(w.db.feedLists).getSingle();
        expect(list.problemsJson, contains('signature'));

        // ...and unsubscribing unfollows it, keeping the star (D14).
        await w.lists.unsubscribe(list.id);
        final kept = await w.db.select(w.db.feeds).getSingle();
        expect(kept.followed, isFalse);
        expect((await w.db.select(w.db.items).get()).map((i) => i.itemId), [
          'https://example.com/posts/hello',
        ]);
        expect(await w.db.select(w.db.feedLists).get(), isEmpty);
      },
    );

    test('a source the list drops is unfollowed; others stay', () async {
      final read = await readList();
      final listId = await w.lists.subscribe(read);
      final feed = await w.db.select(w.db.feeds).getSingle();
      // The list as read again, without the example feed.
      final dropped = ListRead(
        url: read.url,
        check: FeedListCheck(
          problems: const [],
          sources: read.check.sources.take(2).toList(),
          title: read.check.title,
        ),
      );
      expect(await w.lists.subscribe(dropped), listId, reason: 'same list');
      // Unfollowed; with nothing starred, gone (D14).
      expect(
        await (w.db.select(
          w.db.feeds,
        )..where((f) => f.id.equals(feed.id))).get(),
        isEmpty,
      );
    });

    test('a feed two lists name stays until both let it go', () async {
      final read = await readList();
      final first = await w.lists.subscribe(read);
      final second = await w.lists.subscribe(
        ListRead(url: Uri.parse('https://example.com/2'), check: read.check),
      );
      final feed = await w.db.select(w.db.feeds).getSingle();
      await w.lists.unsubscribe(first);
      expect((await w.feed(feed.id)).listId, second);
      await w.lists.unsubscribe(second);
      expect(await w.db.select(w.db.feeds).get(), isEmpty);
    });

    test('pulling a list reads it again, then only its feeds', () async {
      final id = await w.lists.subscribe(await readList());
      await w.db
          .into(w.db.feeds)
          .insert(
            FeedsCompanion.insert(
              url: 'https://other.example/feed.ansybl',
              addedAt: w.now,
            ),
          );
      w.requests.clear();
      final results = await w.refresher.refreshList(id);
      expect(results, hasLength(1));
      final asked = [for (final r in w.requests) '${r.url}'];
      expect(asked, contains(listUrl));
      expect(asked, contains('$exampleRoot/posts/head.ansybl'));
      expect(asked, isNot(contains('https://other.example/feed.ansybl')));
    });

    test('no connection is no problem of the list (D40)', () async {
      final id = await w.lists.subscribe(await readList());
      final before = await w.db.select(w.db.feedLists).getSingle();
      w.offline = true;
      w.now = w.now.add(const Duration(days: 2));
      final results = await w.refresher.refreshList(id);
      expect(results.values, [RefreshResult.offline]);
      expect(await w.db.select(w.db.feedLists).getSingle(), before);
    });

    test('a feed kept by the person stays when the list goes', () async {
      final listId = await w.lists.subscribe(await readList());
      final feed = await w.db.select(w.db.feeds).getSingle();
      await w.lists.keepFollowing(feed.id);
      await w.lists.unsubscribe(listId);
      expect((await w.feed(feed.id)).followed, isTrue);
    });
  });
}
