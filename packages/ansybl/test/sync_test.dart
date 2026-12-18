// Reading 1.1 feeds over HTTP (ANSYBL-CHUNK §10): a first fetch, then polls
// that fetch only what's new. The server serves the 1.1 fixtures, a step at
// a time, as a host would: ETags, 304s and byte ranges.

import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const _hex = '6c31041268f471609c79f5f2dbcc38e4a4ab2f4d416109a4e09fcf50fd0f0062';
final root = Uri.parse('https://example.com/feeds/$_hex');

/// Serves one fixture folder as the feed root at [root], honouring
/// `If-None-Match` and `Range`, and records every request.
class FeedHost {
  String? dir;
  final requests = <http.BaseRequest>[];

  /// Answer ranges with the whole object, as some hosts do.
  bool ignoreRanges = false;

  late final client = MockClient((request) async {
    requests.add(request);
    final url = '${request.url}';
    final prefix = '$root/';
    final file = File(
      'test/fixtures/1.1/$dir/${url.startsWith(prefix) ? url.substring(prefix.length) : '-'}',
    );
    if (!url.startsWith(prefix) || !file.existsSync()) {
      return http.Response('not found', 404);
    }
    final bytes = file.readAsBytesSync();
    final etag = '"${blake3Hash(bytes).substring(3, 19)}"';
    if (request.headers['If-None-Match'] == etag) {
      return http.Response('', 304, headers: {'etag': etag});
    }
    final range = request.headers['Range'];
    if (range != null && !ignoreRanges) {
      final from = int.parse(RegExp(r'^bytes=(\d+)-$').firstMatch(range)![1]!);
      if (from >= bytes.length) return http.Response('', 416);
      return http.Response.bytes(
        bytes.sublist(from),
        206,
        headers: {'etag': etag},
      );
    }
    return http.Response.bytes(bytes, 200, headers: {'etag': etag});
  });

  void clear() => requests.clear();

  List<String> get paths => [
    for (final r in requests) '${r.url}'.substring('$root/'.length),
  ];
}

FeedReader11 reader(FeedHost host, {int rangeThreshold = 16384}) =>
    FeedReader11(
      FeedClient(client: host.client, userAgent: 'ansybl-test'),
      rangeThreshold: rangeThreshold,
    );

Future<SyncChecked> follow(FeedHost host, String dir, {FeedReader11? r}) async {
  host.dir = dir;
  final result = await (r ?? reader(host)).follow(root);
  expect(result, isA<SyncChecked>());
  return result as SyncChecked;
}

/// The guids of [entries], for comparing with the fixtures.
List<String> guids(List<Entry11> entries) => [for (final e in entries) e.guid];

void main() {
  late FeedHost host;
  setUp(() => host = FeedHost());

  final expected = jsonDecode(
    File('test/fixtures/1.1/expected.json').readAsStringSync(),
  ) as Map<String, Object?>;
  List<String> expectedGuids(String fixture, int step) => [
    for (final e
        in (((expected[fixture]! as Map)['steps']! as List)[step]
                as Map)['entries']!
            as List)
      (e as Map)['guid']! as String,
  ];

  test(
    'first fetch: manifest, key bundle, head, index and chunks, checked',
    () async {
      final first = await follow(host, 'spec/feeds/$_hex');
      expect(first.problems, isEmpty);
      expect(guids(first.entries), expectedGuids('spec', 0));
      expect(first.state.fingerprint, 'b3:$_hex');
      expect(first.state.posts.totalCount, 6);
      expect(first.manifest?['title'], 'Field Notes');
      expect(first.state.headEtag, isNotNull);
    },
  );

  test('first fetch with little history reads only the newest chunk', () async {
    host.dir = 'spec/feeds/$_hex';
    final first = await reader(host).follow(root, history: 1) as SyncChecked;
    expect(first.problems, isEmpty);
    expect(guids(first.entries), expectedGuids('spec', 0).sublist(3));
    expect(host.paths, isNot(contains('posts/chunk/000000.ansybl')));
    // The count still covers the chunk not read, from the index.
    expect(first.state.posts.totalCount, 6);
  });

  test(
    'a poll with nothing new costs one conditional request (a 304)',
    () async {
      final first = await follow(host, 'spec/feeds/$_hex');
      host.clear();
      final r = await reader(host).poll(first.state);
      expect(r, isA<SyncUnchanged>());
      expect(host.paths, ['posts/head.ansybl']);
      expect(
        host.requests.single.headers['If-None-Match'],
        first.state.headEtag,
      );
    },
  );

  group('new entries in the open chunk', () {
    test('fetched as a range: no If-Range, identity encoding', () async {
      final r = reader(host, rangeThreshold: 0);
      final first = await follow(host, 'grows-in-open-chunk/1/$_hex', r: r);
      host
        ..dir = 'grows-in-open-chunk/2/$_hex'
        ..clear();
      final next = await r.poll(first.state) as SyncChecked;
      expect(next.problems, isEmpty);
      expect(
        guids(next.entries),
        expectedGuids('grows-in-open-chunk', 1).sublist(5),
      );
      // The sealed chunk isn't fetched again (CHUNK §10.2). (The index is:
      // the publisher rewrote it, so the head's index_tip changed.)
      expect(host.paths.first, 'posts/head.ansybl');
      expect(host.paths.last, 'posts/chunk/000001.ansybl');
      expect(host.paths, isNot(contains('posts/chunk/000000.ansybl')));
      final range = host.requests.last.headers;
      expect(range['Range'], 'bytes=${first.state.posts.openBytes}-');
      expect(range['Accept-Encoding'], 'identity');
      expect(range.containsKey('If-Range'), isFalse);
      expect(next.state.posts.totalCount, 6);
    });

    test('fetched whole when small, held entries checked again', () async {
      final first = await follow(host, 'grows-in-open-chunk/1/$_hex');
      host
        ..dir = 'grows-in-open-chunk/2/$_hex'
        ..clear();
      final next = await reader(host).poll(first.state) as SyncChecked;
      expect(next.problems, isEmpty);
      expect(
        guids(next.entries),
        expectedGuids('grows-in-open-chunk', 1).sublist(5),
      );
      expect(host.requests.last.headers.containsKey('Range'), isFalse);
    });

    test('a host that ignores the range: the whole chunk is checked', () async {
      final r = reader(host, rangeThreshold: 0);
      final first = await follow(host, 'grows-in-open-chunk/1/$_hex', r: r);
      host
        ..dir = 'grows-in-open-chunk/2/$_hex'
        ..ignoreRanges = true;
      final next = await r.poll(first.state) as SyncChecked;
      expect(next.problems, isEmpty);
      expect(
        guids(next.entries),
        expectedGuids('grows-in-open-chunk', 1).sublist(5),
      );
    });
  });

  test(
    'past a seal: the rest of the old chunk with its seal, then the new one',
    () async {
      final first = await follow(host, 'grows-past-a-seal/1/$_hex');
      host
        ..dir = 'grows-past-a-seal/2/$_hex'
        ..clear();
      final next = await reader(host).poll(first.state) as SyncChecked;
      expect(next.problems, isEmpty, reason: next.problems.join('\n'));
      expect(
        guids(next.entries),
        expectedGuids('grows-past-a-seal', 1).sublist(3),
      );
      expect(host.paths, [
        'posts/head.ansybl',
        'posts/index.ansybl',
        'posts/chunk/000000.ansybl',
        'posts/chunk/000001.ansybl',
      ]);
      expect(
        host.requests[2].headers['Range'],
        'bytes=${first.state.posts.openBytes}-',
      );
      expect(next.state.posts.seq, 1);
      expect(next.state.posts.totalCount, 6);

      // And the poll after that is a 304.
      host.clear();
      expect(await reader(host).poll(next.state), isA<SyncUnchanged>());
    },
  );

  test('a rollback is an integrity failure, and the state stays', () async {
    final first = await follow(host, 'rollback-seq/1/$_hex');
    host.dir = 'rollback-seq/2/$_hex';
    final next = await reader(host).poll(first.state) as SyncChecked;
    expect(next.problems.map((p) => p.kind), contains(ProblemKind.regression));
    expect(next.state, same(first.state));
  });

  test(
    'a hard redaction with its record: chunks fetched again, no failure',
    () async {
      final first = await follow(host, 'hard-redaction/1/$_hex');
      host.dir = 'hard-redaction/2/$_hex';
      final next = await reader(host).poll(first.state) as SyncChecked;
      expect(next.problems, isEmpty, reason: next.problems.join('\n'));
      expect(next.rewrittenFrom, 0);
      expect(
        next.entries
            .where((e) => e.kind == EntryKind.redacted)
            .map((e) => e.guid),
        [expectedGuids('hard-redaction', 1)[1]],
      );
    },
  );

  test('the same rewrite without a record is an integrity failure', () async {
    final first = await follow(host, 'hard-redaction-no-record/1/$_hex');
    host.dir = 'hard-redaction-no-record/2/$_hex';
    final next = await reader(host).poll(first.state) as SyncChecked;
    expect(next.problems.map((p) => p.kind), contains(ProblemKind.rewrite));
    expect(next.state, same(first.state));
  });

  test(
    'a stale open chunk: kept to retry, and the head fetched again',
    () async {
      final first = await follow(host, 'stale-open-chunk/$_hex');
      expect(first.problems, isEmpty);
      expect(first.stale, isTrue);
      expect(first.state.headEtag, isNull);
    },
  );

  test('a move is reported', () async {
    final first = await follow(host, 'move/1/$_hex');
    expect(first.movedTo, 'https://new.example/feeds/$_hex/feed.ansybl');
  });

  test('the manifest is fetched again after a day', () async {
    final t = DateTime.utc(2026, 12, 18);
    host.dir = 'spec/feeds/$_hex';
    final first = await reader(host).follow(root, now: t) as SyncChecked;
    host.clear();
    expect(
      await reader(host)
          .poll(first.state, now: t.add(const Duration(hours: 23))),
      isA<SyncUnchanged>(),
    );
    final later = await reader(
      host,
    ).poll(first.state, now: t.add(const Duration(hours: 25))) as SyncChecked;
    expect(later.problems, isEmpty);
    expect(later.manifest?['title'], 'Field Notes');
    expect(later.state.manifestCheckedAt, t.add(const Duration(hours: 25)));
  });

  test(
    'a 1.0 feed document where a manifest was expected is read as 1.0',
    () async {
      final text = File('test/fixtures/1.0/valid.ansybl').readAsStringSync();
      final client = MockClient(
        (request) async =>
            '${request.url}' == 'https://fixtures.example/feed.ansybl'
            ? http.Response.bytes(utf8.encode(text), 200)
            : http.Response('not found', 404),
      );
      final r = FeedReader11(
        FeedClient(client: client, userAgent: 'ansybl-test'),
      );
      final result = await r.follow(
        Uri.parse('https://fixtures.example/feed.ansybl'),
      );
      expect(result, isA<SyncIsFeed10>());
      expect(readFeedDocument((result as SyncIsFeed10).text), isA<FeedRead>());
    },
  );

  test('the state survives a round trip through JSON', () async {
    final first = await follow(host, 'spec/feeds/$_hex');
    final again = FeedSync11.fromJson(
      jsonDecode(jsonEncode(first.state.toJson())) as Map<String, Object?>,
    );
    expect(jsonEncode(again.toJson()), jsonEncode(first.state.toJson()));
  });

  group('Load older', () {
    test(
      'reads the sealed chunk before those held, joined to the chain',
      () async {
        host.dir = 'spec/feeds/$_hex';
        final first =
            await reader(host).follow(root, history: 1) as SyncChecked;
        expect(first.entries.map((e) => e.seq).toSet(), {1});
        host.clear();
        final older =
            await reader(host).loadOlder(first.state, 0) as SyncChecked;
        expect(older.problems, isEmpty);
        expect(guids(older.entries), expectedGuids('spec', 0).sublist(0, 3));
        expect(older.state, same(first.state));
        expect(host.paths, ['posts/index.ansybl', 'posts/chunk/000000.ansybl']);
      },
    );

    test("a chunk that doesn't join the chain is a problem", () async {
      host.dir = 'spec/feeds/$_hex';
      final first = await reader(host).follow(root, history: 1) as SyncChecked;
      // Chunk 0 with an entry dropped since.
      host.dir = 'dropped-entry/$_hex';
      final older = await reader(host).loadOlder(first.state, 0) as SyncChecked;
      expect(older.problems, isNotEmpty);
    });

    test('a chunk the index does not list is a problem', () async {
      host.dir = 'spec/feeds/$_hex';
      final first = await reader(host).follow(root) as SyncChecked;
      final older = await reader(host).loadOlder(first.state, 5) as SyncChecked;
      expect(older.problems.single.kind, ProblemKind.chunkIndex);
      expect(older.entries, isEmpty);
    });
  });

  group('checkMove (CORE §9)', () {
    /// Serves every fixture root of [fixture]'s step 1 and step 2 at their
    /// own feed roots, as two hosts would.
    MockClient twoHosts(String fixture, List<http.BaseRequest> seen) =>
        MockClient((request) async {
          seen.add(request);
          final url = request.url;
          final segments = url.pathSegments;
          final i = segments.indexOf('feeds');
          if (i < 0 || i + 1 >= segments.length) {
            return http.Response('', 404);
          }
          final hex = segments[i + 1];
          final rest = segments.skip(i + 2).join('/');
          // The old address serves step 1; anywhere else, step 2.
          final step =
              url.host == 'example.com' &&
                  Directory('test/fixtures/1.1/$fixture/1/$hex').existsSync()
              ? '1'
              : '2';
          final file = File('test/fixtures/1.1/$fixture/$step/$hex/$rest');
          if (file.existsSync()) {
            return http.Response.bytes(file.readAsBytesSync(), 200);
          }
          return http.Response('', 404);
        });

    Future<(FeedSync11, MoveChecked?)> run(String fixture) async {
      final seen = <http.BaseRequest>[];
      final r = FeedReader11(
        FeedClient(client: twoHosts(fixture, seen), userAgent: 'test'),
      );
      final first = await r.follow(root) as SyncChecked;
      expect(first.movedTo, isNotNull);
      return (first.state, await r.checkMove(first.state));
    }

    test('a move to the same identity is followed, and read', () async {
      final (_, moved) = await run('move');
      expect(moved!.decision.kind, MoveKind.move);
      expect(moved.decision.follow, isTrue);
      expect(moved.target!.state.feedRoot.host, 'new.example');
      expect(moved.target!.problems, isEmpty);
    });

    test('a rotation both bundles name is followed', () async {
      final (held, moved) = await run('rotation');
      expect(moved!.decision.kind, MoveKind.rotation);
      expect(moved.decision.follow, isTrue);
      expect(moved.target!.state.identity, isNot(held.identity));
    });

    test('a move to a stranger is not followed, and says why', () async {
      final (_, moved) = await run('move-to-stranger');
      expect(moved!.decision.follow, isFalse);
      expect(moved.decision.reason, isNotNull);
      expect(moved.target, isNull);
    });

    test('no move announced is null', () async {
      host.dir = 'spec/feeds/$_hex';
      final first = await reader(host).follow(root) as SyncChecked;
      expect(await reader(host).checkMove(first.state), isNull);
    });
  });

  group('readList (LIST §5)', () {
    test("the spec's list, checked against its publisher's bundle", () async {
      host.dir = 'spec/feeds/$_hex';
      final read = await reader(host)
          .readList(Uri.parse('$root/lists/follows.ansybl'));
      expect(read.failure, isNull);
      expect(read.check.problems, isEmpty);
      expect(read.check.title, 'Who I follow');
      expect(read.check.sources, hasLength(2));
      expect(read.check.unlisted, isFalse);
    });

    test('a list that is not there is a failure', () async {
      host.dir = 'spec/feeds/$_hex';
      final read = await reader(host)
          .readList(Uri.parse('$root/lists/nobody.ansybl'));
      expect(read.failure?.statusCode, 404);
    });
  });
}
