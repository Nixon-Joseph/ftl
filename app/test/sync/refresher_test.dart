import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart' hide Feed, Item;
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/data/feed_writer.dart';
import 'package:ftl/sync/loader.dart';
import 'package:ftl/sync/refresher.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

String fixture(String name) =>
    File('../packages/ansybl/test/fixtures/1.0/$name').readAsStringSync();

const feedUrl = 'https://fixtures.example/feed.ansybl';

/// A fake server with one feed address, and a counter of parses.
class World {
  World() {
    db = AppDatabase(NativeDatabase.memory());
    client = MockClient((request) async {
      requests.add(request);
      inFlight++;
      maxInFlight = inFlight > maxInFlight ? inFlight : maxInFlight;
      try {
        await Future<void>.delayed(Duration.zero);
        return await respond(request);
      } finally {
        inFlight--;
      }
    });
    loader = FeedLoader(
      FeedClient(client: client, userAgent: 'test'),
      readAndCheck: (body) {
        parses++;
        return readAndCheck(body);
      },
      run11: runHere11(FeedClient(client: client, userAgent: 'test')),
    );
    refresher = Refresher(
      db: db,
      loader: loader,
      appVersion: '0.1.0',
      clock: () => now,
    );
  }

  late final AppDatabase db;
  late final MockClient client;
  late final FeedLoader loader;
  late final Refresher refresher;
  DateTime now = DateTime.utc(2026, 12, 16, 12);
  final requests = <http.BaseRequest>[];
  int parses = 0;
  int inFlight = 0;
  int maxInFlight = 0;

  /// What the server answers; replace per test.
  Future<http.Response> Function(http.Request) respond = (_) async =>
      http.Response('', 404);

  void serve(String body, {String? etag}) => respond = (request) async {
    if (etag != null && request.headers['If-None-Match'] == etag) {
      return http.Response('', 304);
    }
    return http.Response.bytes(
      utf8.encode(body),
      200,
      headers: {'etag': ?etag},
    );
  };

  Future<Feed> addFeed([String url = feedUrl]) async {
    final id = await db
        .into(db.feeds)
        .insert(FeedsCompanion.insert(url: url, addedAt: now));
    return feedRow(id);
  }

  Future<Feed> feedRow([int id = 1]) =>
      (db.select(db.feeds)..where((f) => f.id.equals(id))).getSingle();

  Future<List<Item>> items([int feedId = 1]) =>
      (db.select(db.items)
            ..where((i) => i.feedId.equals(feedId))
            ..orderBy([(i) => OrderingTerm(expression: i.itemId)]))
          .get();

  Future<List<FeedKey>> keys([int feedId = 1]) =>
      (db.select(db.feedKeys)..where((k) => k.feedId.equals(feedId))).get();
}

/// [doc] with item [index] changed by [change].
String editItem(
  String doc,
  int index,
  void Function(Map<String, Object?> item) change,
) {
  final json = jsonDecode(doc) as Map<String, Object?>;
  change((json['items']! as List)[index] as Map<String, Object?>);
  return jsonEncode(json);
}

void main() {
  late World w;
  setUp(() => w = World());
  tearDown(() => w.db.close());

  group('storing a feed', () {
    test(
      'first fetch stores the feed, trusts its key, and adds items unread',
      () async {
        w.serve(fixture('valid.ansybl'), etag: '"v1"');
        final result = await w.refresher.refresh(await w.addFeed());
        expect(result, RefreshResult.updated);

        final feed = await w.feedRow();
        expect(feed.title, 'FTL test feed');
        expect(feed.support, 'full');
        expect(feed.versionText, 'https://ansybl.org/version/1.0');
        expect(feed.etag, '"v1"');
        expect(feed.notesJson, '[]');
        expect(feed.lastChangeAt?.toUtc(), DateTime.utc(2026, 12, 13, 9));
        expect(feed.failureCount, 0);

        final keys = await w.keys();
        expect(keys.single.status, KeyStatus.trusted);

        final items = await w.items();
        expect(items.map((i) => i.itemId), [
          'https://fixtures.example/p/1',
          'https://fixtures.example/p/2',
          'https://fixtures.example/p/3',
        ]);
        expect(
          items.every(
            (i) => !i.read && i.signatureStatus == SignatureStatus.valid,
          ),
          isTrue,
        );
        expect(items.every((i) => i.signedBy == keys.single.key), isTrue);
        expect(jsonDecode(items.last.raw), isA<Map<String, Object?>>());
      },
    );

    test('a second fetch keeps read state and adds nothing twice', () async {
      w.serve(fixture('valid.ansybl'));
      await w.refresher.refresh(await w.addFeed());
      await (w.db.update(w.db.items))
          .write(const ItemsCompanion(read: Value(true)));

      await w.refresher.refresh(await w.feedRow());
      final items = await w.items();
      expect(items, hasLength(3));
      expect(items.every((i) => i.read), isTrue);
    });

    test('a changed signature makes an item unread again (F4)', () async {
      final doc = fixture('valid.ansybl');
      w.serve(doc);
      await w.refresher.refresh(await w.addFeed());
      await (w.db.update(w.db.items))
          .write(const ItemsCompanion(read: Value(true)));

      w.serve(
        editItem(doc, 2, (item) {
          item['content_text'] = 'Item 1, edited';
          item['signature'] = 'ed25519:${base64.encode(List.filled(64, 7))}';
        }),
      );
      await w.refresher.refresh(await w.feedRow());
      final first = (await w.items()).first;
      expect(first.contentText, 'Item 1, edited');
      expect(first.read, isFalse);
      expect(first.signatureStatus, SignatureStatus.mismatch);
      expect((await w.items()).skip(1).every((i) => i.read), isTrue);
    });

    test('a change to unsigned fields keeps an item read', () async {
      final doc = fixture('valid.ansybl');
      w.serve(doc);
      await w.refresher.refresh(await w.addFeed());
      await (w.db.update(w.db.items))
          .write(const ItemsCompanion(read: Value(true)));

      w.serve(editItem(doc, 0, (item) => item['tags'] = ['changed']));
      await w.refresher.refresh(await w.feedRow());
      final third = (await w.items()).last;
      expect(third.tagsJson, '["changed"]');
      expect(third.read, isTrue);
    });

    test('an item that leaves the feed stays stored (F4)', () async {
      final doc = fixture('valid.ansybl');
      w.serve(doc);
      await w.refresher.refresh(await w.addFeed());

      final json = jsonDecode(doc) as Map<String, Object?>;
      (json['items']! as List).removeLast();
      w.serve(jsonEncode(json));
      await w.refresher.refresh(await w.feedRow());
      expect(await w.items(), hasLength(3));
    });

    test('a different feed key is stored as pending (D16)', () async {
      w.serve(fixture('valid.ansybl'));
      await w.refresher.refresh(await w.addFeed());
      w.serve(fixture('wrong-key.ansybl'));
      await w.refresher.refresh(await w.feedRow());

      final keys = await w.keys();
      expect(
        keys.map((k) => k.status),
        unorderedEquals([KeyStatus.trusted, KeyStatus.pending]),
      );
      expect(
        (await w.items()).every(
          (i) => i.signatureStatus == SignatureStatus.mismatch,
        ),
        isTrue,
      );
    });

    test('schema notes are stored for feed details', () async {
      w.serve(fixture('schema-breaks.ansybl'));
      await w.refresher.refresh(await w.addFeed());
      final notes = jsonDecode((await w.feedRow()).notesJson) as List;
      expect(notes, hasLength(9));
      expect((notes.first as Map)['path'], isNotEmpty);
    });
  });

  group('conditional requests (F3)', () {
    test(
      'the stored ETag is sent, and a 304 changes nothing and parses nothing',
      () async {
        w.serve(fixture('valid.ansybl'), etag: '"v1"');
        await w.refresher.refresh(await w.addFeed());
        expect(w.parses, 1);
        final before = await w.items();

        w.now = w.now.add(const Duration(hours: 1));
        final result = await w.refresher.refresh(await w.feedRow());
        expect(result, RefreshResult.notModified);
        expect(w.requests.last.headers['If-None-Match'], '"v1"');
        expect(w.parses, 1);
        expect((await w.feedRow()).lastFetchAt?.toUtc(), w.now);
        expect(
          (await w.items()).map((i) => i.updatedAt),
          before.map((i) => i.updatedAt),
        );
      },
    );
  });

  group('failures (F3)', () {
    test('a failure backs off and never touches stored items', () async {
      w.serve(fixture('valid.ansybl'));
      await w.refresher.refresh(await w.addFeed());
      final before = await w.items();

      w.respond = (_) async => http.Response('down', 503);
      final expected = [
        const Duration(minutes: 15),
        const Duration(hours: 1),
        const Duration(hours: 6),
        const Duration(days: 1),
        const Duration(days: 1),
      ];
      for (final (i, wait) in expected.indexed) {
        expect(
          await w.refresher.refresh(await w.feedRow()),
          RefreshResult.failed,
        );
        final feed = await w.feedRow();
        expect(feed.failureCount, i + 1);
        expect(feed.nextAttemptAt?.toUtc(), w.now.add(wait));
        expect(feed.lastError, 'httpError');
      }
      expect(
        (await w.items()).map((i) => i.updatedAt),
        before.map((i) => i.updatedAt),
      );

      w.serve(fixture('valid.ansybl'));
      await w.refresher.refresh(await w.feedRow());
      final recovered = await w.feedRow();
      expect(recovered.failureCount, 0);
      expect(recovered.nextAttemptAt, isNull);
      expect(recovered.lastError, isNull);
    });

    test('an unreadable document is a failure with its reason', () async {
      w.serve(fixture('web-page.txt'));
      expect(
        await w.refresher.refresh(await w.addFeed()),
        RefreshResult.failed,
      );
      expect((await w.feedRow()).lastError, 'webPage');
    });

    test('an unsupported version waits for an app update (F6)', () async {
      w.serve(fixture('version-2.0.ansybl'));
      expect(
        await w.refresher.refresh(await w.addFeed()),
        RefreshResult.notSupported,
      );
      final feed = await w.feedRow();
      expect(feed.support, 'none');
      expect(feed.unsupportedByAppVersion, '0.1.0');
      expect(w.refresher.isDue(feed, RefreshTrigger.pull), isFalse);

      w.now = w.now.add(const Duration(hours: 1));

      final updated = Refresher(
        db: w.db,
        loader: w.loader,
        appVersion: '0.2.0',
        clock: () => w.now,
      );
      expect(updated.isDue(feed, RefreshTrigger.appOpen), isTrue);
    });
  });

  test('a permanent redirect updates the stored address (F3)', () async {
    w.respond = (request) async => request.url.toString() == feedUrl
        ? http.Response(
            '',
            301,
            headers: {'location': 'https://new.example/feed.ansybl'},
          )
        : http.Response.bytes(utf8.encode(fixture('valid.ansybl')), 200);
    await w.refresher.refresh(await w.addFeed());
    expect((await w.feedRow()).url, 'https://new.example/feed.ansybl');
  });

  group('which feeds are due', () {
    test(
      'on app open: not within 15 minutes, not during backoff; on pull: always',
      () async {
        w.serve(fixture('valid.ansybl'));
        final fresh = await w.addFeed();
        expect(
          w.refresher.isDue(fresh, RefreshTrigger.appOpen),
          isTrue,
          reason: 'never fetched',
        );

        await w.refresher.refresh(fresh);
        w.now = w.now.add(const Duration(minutes: 14));
        expect(
          w.refresher.isDue(await w.feedRow(), RefreshTrigger.appOpen),
          isFalse,
        );
        expect(
          w.refresher.isDue(await w.feedRow(), RefreshTrigger.pull),
          isTrue,
        );
        w.now = w.now.add(const Duration(minutes: 1));
        expect(
          w.refresher.isDue(await w.feedRow(), RefreshTrigger.appOpen),
          isTrue,
        );

        w.respond = (_) async => http.Response('', 500);
        await w.refresher.refresh(await w.feedRow());
        await w.refresher.refresh(await w.feedRow());
        w.now = w.now.add(const Duration(minutes: 30));
        expect(
          w.refresher.isDue(await w.feedRow(), RefreshTrigger.appOpen),
          isFalse,
          reason: '1 h backoff',
        );
        expect(
          w.refresher.isDue(await w.feedRow(), RefreshTrigger.pull),
          isTrue,
        );
      },
    );

    test('unfollowed feeds are never refreshed', () async {
      await w.addFeed();
      await w.db
          .update(w.db.feeds)
          .write(const FeedsCompanion(followed: Value(false)));
      expect(
        w.refresher.isDue(await w.feedRow(), RefreshTrigger.pull),
        isFalse,
      );
    });
  });

  test(
    'refreshAll: at most 4 at once, and one failure stops nothing',
    () async {
      final doc = fixture('valid.ansybl');
      w.respond = (request) async => request.url.path.contains('broken')
          ? http.Response('', 500)
          : http.Response.bytes(utf8.encode(doc), 200);
      for (var i = 0; i < 9; i++) {
        await w.addFeed('https://fixtures.example/$i/feed.ansybl');
      }
      await w.addFeed('https://fixtures.example/broken/feed.ansybl');

      final results = await w.refresher.refreshAll(RefreshTrigger.appOpen);
      expect(results, hasLength(10));
      expect(
        results.values.where((r) => r == RefreshResult.updated),
        hasLength(9),
      );
      expect(
        results.values.where((r) => r == RefreshResult.failed),
        hasLength(1),
      );
      expect(w.maxInFlight, inInclusiveRange(2, 4));

      final again = await w.refresher.refreshAll(RefreshTrigger.appOpen);
      expect(again, isEmpty, reason: 'nothing is due right after');
    },
  );

  group('offline (F10)', () {
    void noConnection() =>
        w.respond = (_) async =>
            throw http.ClientException('Failed host lookup');

    test('when no feed can be reached, nothing is stored', () async {
      w.serve(fixture('valid.ansybl'));
      await w.refresher.refresh(await w.addFeed());
      await w.addFeed('https://fixtures.example/2/feed.ansybl');
      final before = await w.db.select(w.db.feeds).get();

      noConnection();
      final results = await w.refresher.refreshAll(RefreshTrigger.pull);
      expect(results.values, everyElement(RefreshResult.offline));
      expect(results, hasLength(2));
      final after = await w.db.select(w.db.feeds).get();
      expect(after.map((f) => f.failureCount), everyElement(0));
      expect(after.map((f) => f.lastError), everyElement(isNull));
      expect(after.map((f) => f.lastFetchAt), before.map((f) => f.lastFetchAt));
    });

    test('when some feeds answer, the unreachable ones fail', () async {
      final doc = fixture('valid.ansybl');
      w.respond = (request) async => request.url.path.contains('gone')
          ? throw http.ClientException('Failed host lookup')
          : http.Response.bytes(utf8.encode(doc), 200);
      await w.addFeed();
      final gone = await w.addFeed('https://fixtures.example/gone/feed.ansybl');

      final results = await w.refresher.refreshAll(RefreshTrigger.pull);
      expect(results[gone.id], RefreshResult.failed);
      expect(
        results.values.where((r) => r == RefreshResult.updated),
        hasLength(1),
      );
      final stored = await w.feedRow(gone.id);
      expect(stored.lastError, 'network');
      expect(stored.failureCount, 1);
    });

    test(
      'one feed that can\'t connect is offline, and stores nothing',
      () async {
        noConnection();
        final feed = await w.addFeed();
        expect(await w.refresher.refresh(feed), RefreshResult.offline);
        expect((await w.feedRow()).failureCount, 0);
      },
    );

    test('a timeout or server error is still the feed failing', () async {
      w.respond = (_) async => http.Response('', 500);
      await w.addFeed();
      final results = await w.refresher.refreshAll(RefreshTrigger.pull);
      expect(results.values.single, RefreshResult.failed);
    });
  });

  test('reading and checking runs in a background isolate', () async {
    final checked = await readAndCheckInIsolate(fixture('item-own-key.ansybl'));
    expect(checked.result, isA<FeedRead>());
    expect(checked.checks.map((c) => c.status.name), [
      'valid',
      'mismatch',
      'valid',
      'valid',
    ]);
  });

  test('backoff durations', () {
    expect(
      [for (var i = 0; i <= 5; i++) backoffAfter(i)],
      [
        Duration.zero,
        const Duration(minutes: 15),
        const Duration(hours: 1),
        const Duration(hours: 6),
        const Duration(days: 1),
        const Duration(days: 1),
      ],
    );
  });
}
