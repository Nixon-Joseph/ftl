import 'dart:convert';
import 'dart:typed_data';

import '../client.dart';
import '../crypto.dart';
import '../detect.dart';
import '../v1_0/check.dart' show SignatureStatus;
import 'check.dart';
import 'chunk.dart';
import 'hash.dart';
import 'list.dart';
import 'move.dart';
import 'signing.dart';
import 'walker.dart';

/// What FTL keeps of a followed 1.1 feed between polls.
final class FeedSync11 {
  const FeedSync11({
    required this.feedRoot,
    required this.identity,
    required this.manifestCheckedAt,
    required this.posts,
    this.headEtag,
  });

  /// Where the feed root is.
  final Uri feedRoot;

  /// The identity key, `ed25519:…`, from the key bundle verified on the
  /// first fetch. Every object under the root is checked against it.
  final String identity;

  /// When the manifest and key bundle were last fetched: again at least
  /// every 24 hours, to find a move (ANSYBL-CORE §9).
  final DateTime manifestCheckedAt;

  /// The `posts` feed as held.
  final FeedTypeState posts;

  /// The head's ETag, for `If-None-Match`; `null` to fetch it whole, as
  /// after a stale cache.
  final String? headEtag;

  Ed25519PublicKey get key => Ed25519PublicKey.parse(identity);

  String get fingerprint => key.fingerprint;

  FeedSync11 copyWith({
    DateTime? manifestCheckedAt,
    FeedTypeState? posts,
    String? headEtag,
    bool clearEtag = false,
  }) => FeedSync11(
    feedRoot: feedRoot,
    identity: identity,
    manifestCheckedAt: manifestCheckedAt ?? this.manifestCheckedAt,
    posts: posts ?? this.posts,
    headEtag: clearEtag ? null : (headEtag ?? this.headEtag),
  );

  Map<String, Object?> toJson() => {
    'feed_root': '$feedRoot',
    'identity': identity,
    'manifest_checked_at': manifestCheckedAt.toUtc().toIso8601String(),
    'posts': posts.toJson(),
    'head_etag': ?headEtag,
  };

  static FeedSync11 fromJson(Map<String, Object?> json) => FeedSync11(
    feedRoot: Uri.parse(json['feed_root']! as String),
    identity: json['identity']! as String,
    manifestCheckedAt: DateTime.parse(json['manifest_checked_at']! as String),
    posts: FeedTypeState.fromJson(
      (json['posts']! as Map).cast<String, Object?>(),
    ),
    headEtag: json['head_etag'] as String?,
  );
}

/// What reading a 1.1 feed came to.
sealed class Sync11 {
  const Sync11();
}

/// The head hasn't changed since the last poll (304): one small request.
final class SyncUnchanged extends Sync11 {
  const SyncUnchanged();
}

/// The feed was read. Store [state], add [entries], show [problems].
final class SyncChecked extends Sync11 {
  const SyncChecked({
    required this.state,
    required this.entries,
    this.problems = const [],
    this.stale = false,
    this.rewrittenFrom,
    this.movedTo,
    this.manifest,
  });

  /// What to keep for the next poll. After an integrity problem it is the
  /// previous state: nothing is repaired silently (ANSYBL-CHUNK §13).
  final FeedSync11 state;

  /// Entries newly read and checked, oldest first. Each carries its own
  /// signature status.
  final List<Entry11> entries;

  final List<Problem> problems;

  /// The open chunk was older than its head: retry later (CHUNK §8.1).
  final bool stale;

  /// After a signed rewrite (CHUNK §9.2): entries held from this chunk on
  /// are to be replaced by [entries].
  final int? rewrittenFrom;

  /// Where the feed says it has moved (ANSYBL-CORE §9): check the new root
  /// and decide with `resolveMove`.
  final String? movedTo;

  /// The manifest, when it was fetched: its title and other details.
  final Map<String, Object?>? manifest;

  bool get ok => problems.isEmpty;
}

/// The address holds an Ansybl 1.0 feed document, not a 1.1 manifest:
/// read it as 1.0 (ANSYBL-CHUNK §12).
final class SyncIsFeed10 extends Sync11 {
  const SyncIsFeed10(this.text);

  final String text;
}

/// Not a 1.1 feed root, nor a 1.0 feed.
final class SyncNotAFeed extends Sync11 {
  const SyncNotAFeed(this.version);

  final VersionInfo version;
}

/// A fetch failed; nothing held is affected (F3).
final class SyncFailed extends Sync11 {
  const SyncFailed(this.path, this.failure);

  final String path;
  final FetchFailed failure;
}

/// What checking a followed feed's announced move came to (ANSYBL-CORE
/// §9): whether to follow it, and the new feed root read when it is.
final class MoveChecked {
  const MoveChecked({required this.decision, this.target, this.failure});

  final MoveDecision decision;

  /// The new feed root's first fetch, when [MoveDecision.follow].
  final SyncChecked? target;

  /// The new feed root couldn't be fetched: try again later.
  final SyncFailed? failure;
}

/// A feed list read and checked against its publisher's key bundle
/// (ANSYBL-LIST §5 step 1).
final class ListRead {
  const ListRead({required this.url, required this.check, this.failure});

  /// Where the list was read, after redirects. For an unlisted list this
  /// address is the secret: never shown to others (ANSYBL-LIST §3.2).
  final Uri url;

  /// The list's check: use it only when [FeedListCheck.ok].
  final FeedListCheck check;

  /// The list or its publisher's key bundle couldn't be fetched.
  final FetchFailed? failure;
}

class _Abort implements Exception {
  const _Abort(this.result);

  final SyncFailed result;
}

/// Reads Ansybl 1.1 feed roots over a [FeedClient] (ANSYBL-CHUNK §10).
final class FeedReader11 {
  FeedReader11(this.client, {this.rangeThreshold = 16384});

  final FeedClient client;

  /// The range-or-whole threshold of ANSYBL-CHUNK §8.2: fetch only the
  /// appended bytes when the open chunk is over this size and the delta is
  /// under half of it; fetch it whole otherwise. A chunk that was sealed
  /// since is always fetched from where the held bytes end.
  final int rangeThreshold;

  /// How often the manifest and key bundle are fetched again, at least
  /// (ANSYBL-CORE §9).
  static const manifestInterval = Duration(hours: 24);

  Uri _url(Uri root, String path) {
    final base = '$root'.endsWith('/') ? '$root' : '$root/';
    return Uri.parse('$base$path');
  }

  /// The feed root of [address]: a feed root, or its manifest's URL.
  static Uri rootOf(Uri address) {
    final segments = address.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segments.isNotEmpty && segments.last == 'feed.ansybl') {
      segments.removeLast();
    }
    return address.replace(pathSegments: segments);
  }

  /// Fetches [path] under [root]: the bytes, or `null` for a 404.
  Future<BytesOk?> _get(
    Uri root,
    String path, {
    String? etag,
    int? from,
  }) async {
    final result = await client.fetchBytes(
      _url(root, path),
      etag: etag,
      rangeFrom: from,
    );
    return switch (result) {
      final BytesOk ok => ok,
      BytesNotModified() || BytesRangeNotSatisfiable() => null,
      BytesFailed(:final failure) when failure.statusCode == 404 => null,
      BytesFailed(:final failure) => throw _Abort(SyncFailed(path, failure)),
    };
  }

  /// Reads a feed for the first time (ANSYBL-CHUNK §10.1): the manifest
  /// and key bundle, the head, the index, and the newest chunks holding at
  /// least [history] entries, each checked.
  ///
  /// [address] is the feed root or its manifest. If it holds a 1.0 feed
  /// document instead, the result is [SyncIsFeed10].
  Future<Sync11> follow(Uri address, {int history = 100, DateTime? now}) async {
    final root = rootOf(address);
    try {
      final manifestBytes = await _get(root, 'feed.ansybl');
      if (manifestBytes == null) {
        // Maybe the address is a 1.0 feed document itself.
        final direct = await client.fetch(address);
        if (direct case FetchOk(:final body)) {
          return _asFeed10(body) ?? const SyncNotAFeed(_unknown);
        }
        return const SyncNotAFeed(_unknown);
      }
      final text = utf8.decode(manifestBytes.bytes, allowMalformed: true);
      final asOld = _asFeed10(text);
      if (asOld != null) return asOld;

      final etags = <String, String?>{};
      final check = await checkFeedRoot11(
        (path) async {
          if (path == 'feed.ansybl') return manifestBytes.bytes;
          final got = await _get(root, path);
          etags[path] = got?.etag;
          return got?.bytes;
        },
        feedRoot: root,
        history: history,
      );

      final posts = check.feeds['posts'];
      final state = check.key == null || posts?.state == null
          ? null
          : FeedSync11(
              feedRoot: root,
              identity: check.key!.encoded,
              manifestCheckedAt: (now ?? DateTime.now()).toUtc(),
              posts: posts!.state!,
              headEtag: posts.stale ? null : etags['posts/head.ansybl'],
            );
      if (state == null) {
        return SyncChecked(
          state: FeedSync11(
            feedRoot: root,
            identity: check.key?.encoded ?? '',
            manifestCheckedAt: (now ?? DateTime.now()).toUtc(),
            posts: _empty,
          ),
          entries: posts?.entries ?? const [],
          problems: check.problems,
          movedTo: check.movedTo,
          manifest: check.manifest,
        );
      }
      return SyncChecked(
        state: state,
        entries: posts!.entries,
        problems: check.problems,
        stale: posts.stale,
        movedTo: check.movedTo,
        manifest: check.manifest,
      );
    } on _Abort catch (e) {
      return e.result;
    }
  }

  static const _unknown = VersionInfo(
    shape: DocumentShape.unknown,
    support: Support.none,
  );

  static const _empty = FeedTypeState(
    seq: 0,
    totalCount: 0,
    tip: zeroHash,
    indexTip: zeroHash,
    openBytes: 0,
    openCount: 0,
    openTip: zeroHash,
    chunkStartTip: zeroHash,
    rewrites: 0,
    lineHashes: {},
  );

  Sync11? _asFeed10(String text) {
    try {
      final version = detectVersion(jsonDecode(text));
      return switch (version.shape) {
        DocumentShape.feedDocument => SyncIsFeed10(text),
        DocumentShape.manifest => null,
        DocumentShape.list => SyncNotAFeed(version),
        DocumentShape.unknown => SyncNotAFeed(version),
      };
    } on FormatException {
      return const SyncNotAFeed(_unknown);
    }
  }

  /// Polls a followed feed (ANSYBL-CHUNK §10.2): the head with
  /// `If-None-Match`, and only what's new after it.
  Future<Sync11> poll(FeedSync11 held, {DateTime? now}) async {
    final at = (now ?? DateTime.now()).toUtc();
    try {
      return await _poll(held, at);
    } on _Abort catch (e) {
      return e.result;
    }
  }

  Future<Sync11> _poll(FeedSync11 held, DateTime now) async {
    final root = held.feedRoot;
    final key = held.key;
    final problems = <Problem>[];
    void fail(ProblemKind kind, String where, String message) =>
        problems.add(Problem(kind, where, message));
    var state = held;

    // The manifest and key bundle, at least daily (CORE §9).
    Map<String, Object?>? manifest;
    String? movedTo;
    if (now.difference(held.manifestCheckedAt) >= manifestInterval) {
      final m = await _getJson(root, 'feed.ansybl', fail);
      final b = await _getJson(root, 'keys.ansybl', fail);
      if (m != null && b != null) {
        if (b['identity'] != held.identity) {
          fail(
            ProblemKind.fingerprint,
            'keys.ansybl',
            "the identity key changed without a rotation: it isn't trusted",
          );
        }
        await _verify(b, key, 'keys.ansybl', fail);
        await _verify(m, key, 'feed.ansybl', fail);
        if (m['moved_to'] case final String to) movedTo = to;
        manifest = m;
      }
      if (problems.isNotEmpty) {
        return SyncChecked(state: held, entries: const [], problems: problems);
      }
      state = state.copyWith(manifestCheckedAt: now);
    }

    // The head (CHUNK §10.2 step 1).
    final headResult = await client.fetchBytes(
      _url(root, 'posts/head.ansybl'),
      etag: held.headEtag,
    );
    final BytesOk headOk;
    switch (headResult) {
      case BytesNotModified():
        return manifest == null
            ? const SyncUnchanged()
            : SyncChecked(
                state: state,
                entries: const [],
                movedTo: movedTo,
                manifest: manifest,
              );
      case BytesFailed(:final failure):
        return SyncFailed('posts/head.ansybl', failure);
      case BytesRangeNotSatisfiable():
        throw StateError('no range was asked for');
      case final BytesOk ok:
        headOk = ok;
    }
    final head = _decode(headOk.bytes);
    if (head == null) {
      fail(ProblemKind.structure, 'posts/head.ansybl', 'is not a JSON object');
      return SyncChecked(state: held, entries: const [], problems: problems);
    }
    await _verify(head, key, 'posts/head.ansybl', fail);
    final seq = head['seq'];
    final openBytes = head['open_bytes'];
    final openCount = head['open_count'];
    final totalCount = head['total_count'];
    final headTip = head['tip'];
    final indexTip = head['index_tip'];
    if (head['type'] != 'feed_head' ||
        head['feed'] != 'posts' ||
        seq is! int ||
        openBytes is! int ||
        openCount is! int ||
        totalCount is! int ||
        !isHash(headTip) ||
        !isHash(indexTip)) {
      fail(ProblemKind.structure, 'posts/head.ansybl', 'is not a posts head');
    }
    if (problems.isNotEmpty) {
      return SyncChecked(state: held, entries: const [], problems: problems);
    }
    seq as int;
    openBytes as int;
    openCount as int;
    totalCount as int;
    final prev = held.posts;

    // Rollback (CHUNK §4).
    if (seq < prev.seq) {
      fail(
        ProblemKind.regression,
        'posts/head.ansybl',
        'seq went down from ${prev.seq} to $seq',
      );
    }
    if (totalCount < prev.totalCount) {
      fail(
        ProblemKind.regression,
        'posts/head.ansybl',
        'total_count went down from ${prev.totalCount} to $totalCount',
      );
    }
    if (problems.isNotEmpty) {
      return SyncChecked(state: held, entries: const [], problems: problems);
    }

    // The index, if it changed, and any new rewrite records (step 1).
    Map<String, Object?>? index;
    var rewrites = prev.rewrites;
    if (indexTip != prev.indexTip) {
      index = await _getJson(root, 'posts/index.ansybl', fail);
      if (index != null) {
        await _verify(index, key, 'posts/index.ansybl', fail);
        if (objectHash(index) != indexTip) {
          fail(
            ProblemKind.chunkIndex,
            'posts/head.ansybl',
            "index_tip isn't the hash of index.ansybl",
          );
        }
        final records = index['rewrites'] is List
            ? (index['rewrites']! as List).whereType<Map<String, Object?>>()
            : const <Map<String, Object?>>[];
        if (records.length > prev.rewrites) {
          return _reread(held, records.skip(prev.rewrites), index, now);
        }
        rewrites = records.length;
      }
      if (problems.isNotEmpty) {
        return SyncChecked(state: held, entries: const [], problems: problems);
      }
    }

    final walker = ChainWalker(
      key: key,
      type: 'posts',
      fail: fail,
      held: prev.lineHashes,
      tip: prev.openTip,
      lastGuid: prev.lastGuid,
      guids: prev.lineHashes.keys,
    );
    var stale = false;
    var heldBytes = prev.openBytes;
    var heldCount = prev.openCount;
    var openTip = prev.openTip;
    var chunkStartTip = prev.chunkStartTip;
    String? lastGuid = prev.lastGuid;

    if (seq == prev.seq &&
        openBytes == prev.openBytes &&
        headTip != prev.openTip) {
      // Nothing appended, yet the tip moved: the held chain was rewritten,
      // with no new rewrite record (CHUNK §9.2).
      fail(
        ProblemKind.rewrite,
        'posts/head.ansybl',
        'the held entries changed without a rewrite record',
      );
      return SyncChecked(state: held, entries: const [], problems: problems);
    }
    if (seq == prev.seq && openBytes < prev.openBytes) {
      fail(
        ProblemKind.regression,
        'posts/head.ansybl',
        'the open chunk got shorter without a rewrite record',
      );
      return SyncChecked(state: held, entries: const [], problems: problems);
    }

    // The rest of the chunk held open last time (steps 2 and 3).
    if (openBytes > prev.openBytes || seq > prev.seq) {
      final path = chunkPath('posts', prev.seq);
      final sealed = seq > prev.seq;
      final useRange =
          sealed ||
          (openBytes > rangeThreshold &&
              openBytes - prev.openBytes < openBytes ~/ 2);
      final got = await client.fetchBytes(
        _url(root, path),
        rangeFrom: useRange ? prev.openBytes : null,
      );
      ParsedChunk? appended;
      ParsedChunk? whole;
      switch (got) {
        case BytesOk(:final bytes, partial: true):
          appended = parseChunk(
            bytes,
            offset: prev.openBytes,
            firstLine: prev.openCount + 2,
          );
          final first = appended.lines.firstOrNull?.object;
          if (first != null &&
              first['type'] != 'chunk_seal' &&
              first['prev'] != prev.openTip) {
            // The held prefix no longer holds (CHUNK §8.1 step 1).
            final again = await _get(root, path);
            if (again == null) {
              fail(ProblemKind.missing, path, 'is missing');
            } else {
              whole = parseChunk(again.bytes);
            }
            appended = null;
          }
        case BytesOk(:final bytes):
          whole = parseChunk(bytes);
        case BytesRangeNotSatisfiable():
          // Shorter than what's held, with no new rewrite record: a stale
          // cache (CHUNK §8.1 step 3).
          stale = true;
        case BytesNotModified():
          stale = true;
        case BytesFailed(:final failure):
          if (failure.statusCode == 404) {
            fail(ProblemKind.missing, path, 'is missing');
          } else {
            return SyncFailed(path, failure);
          }
      }

      List<ChunkLine> lines;
      if (whole != null) {
        // Checked again from its header; held entries are known by guid.
        final all = walker.readable(whole, path);
        final check = ChainWalker(
          key: key,
          type: 'posts',
          fail: fail,
          held: prev.lineHashes,
          tip: prev.chunkStartTip,
          lastGuid: null,
        );
        if (all.isNotEmpty) await check.header(all.first, path, prev.seq);
        lines = [];
        for (final line in all.skip(1)) {
          if (line.object!['type'] == 'chunk_seal') {
            lines.add(line);
            continue;
          }
          if (line.end <= prev.openBytes) {
            await check.entry(line, path, prev.seq);
          } else {
            lines.add(line);
          }
        }
        if (check.diverged.isNotEmpty) {
          fail(
            ProblemKind.rewrite,
            path,
            'entries held from chunk ${prev.seq} changed without a rewrite record',
          );
        }
        walker
          ..tip = check.tip
          ..lastGuid = check.lastGuid;
      } else {
        lines = appended == null ? [] : walker.readable(appended, path);
      }

      if (!stale) {
        final chunkEnd = whole?.length ?? appended?.length ?? prev.openBytes;
        ChunkLine? sealLine;
        for (final line in lines) {
          if (line.object!['type'] == 'chunk_seal') {
            sealLine = line;
            break;
          }
          await walker.entry(line, path, prev.seq);
          if (!sealed && line.end > openBytes) continue;
          heldBytes = line.end;
          heldCount++;
          openTip = walker.tip;
          lastGuid = walker.lastGuid;
        }
        if (sealed) {
          if (sealLine == null) {
            fail(
              ProblemKind.seal,
              path,
              "is before the open chunk but isn't sealed",
            );
          } else {
            await _checkSeal(
              sealLine,
              path,
              prev.seq,
              walker: walker,
              count: heldCount,
              bytes: heldBytes,
              index: index,
              fail: fail,
            );
          }
        } else if (chunkEnd < openBytes &&
            problems.isEmpty &&
            (whole == null || whole.trailing == 0)) {
          stale = true;
        }
      }
    }

    // Chunks sealed since, then the new open chunk, whole (step 3).
    var total = prev.totalCount - prev.openCount + heldCount;
    for (var s = prev.seq + 1; s <= seq && !stale; s++) {
      final path = chunkPath('posts', s);
      final got = await _get(root, path);
      if (got == null) {
        fail(ProblemKind.missing, path, 'is missing');
        break;
      }
      final chunk = parseChunk(got.bytes);
      final lines = walker.readable(chunk, path);
      if (lines.isEmpty) {
        fail(ProblemKind.structure, path, 'first line is not a chunk_header');
        break;
      }
      final isOpen = s == seq;
      if (isOpen) {
        chunkStartTip = walker.tip;
        heldBytes = lines.first.end;
        heldCount = 0;
        openTip = walker.tip;
      }
      final before = problems.length;
      await walker.header(lines.first, path, s);
      final rest = lines.skip(1).toList();
      final sealLine =
          rest.isNotEmpty && rest.last.object!['type'] == 'chunk_seal'
          ? rest.removeLast()
          : null;
      final chunkEntries = <Entry11>[];
      for (final line in rest) {
        chunkEntries.add(await walker.entry(line, path, s));
        if (isOpen && line.end <= openBytes) {
          heldBytes = line.end;
          heldCount++;
          openTip = walker.tip;
          lastGuid = walker.lastGuid;
        }
      }
      if (!isOpen) {
        total += chunkEntries.length;
        lastGuid = walker.lastGuid;
        if (sealLine == null) {
          fail(
            ProblemKind.seal,
            path,
            "is before the open chunk but isn't sealed",
          );
        } else {
          await walker.seal(
            sealLine,
            path,
            s,
            size: rest.isEmpty ? lines.first.end : rest.last.end,
            chunkEntries: chunkEntries,
            indexPath: 'posts/index.ansybl',
            listed: _record(index, s),
            indexKnown: index != null,
          );
        }
      } else {
        total += heldCount;
        if (sealLine != null) {
          fail(ProblemKind.structure, path, 'is the open chunk but has a seal');
        }
        if (chunk.length < openBytes && problems.length == before) {
          stale = true;
        }
      }
    }
    if (seq == prev.seq) total = prev.totalCount - prev.openCount + heldCount;

    if (!stale) {
      if (openTip != headTip) {
        fail(
          ProblemKind.tip,
          'posts/head.ansybl',
          "tip isn't the hash of the last entry",
        );
      }
      if (heldCount != openCount) {
        fail(
          ProblemKind.counts,
          'posts/head.ansybl',
          'open_count is $openCount; the open chunk has $heldCount',
        );
      }
      if (total != totalCount) {
        fail(
          ProblemKind.counts,
          'posts/head.ansybl',
          'total_count is $totalCount; the feed has $total',
        );
      }
    }

    final integrity = problems.isNotEmpty;
    final next = FeedTypeState(
      seq: seq,
      totalCount: total,
      tip: headTip! as String,
      indexTip: indexTip! as String,
      openBytes: heldBytes,
      openCount: heldCount,
      openTip: openTip,
      chunkStartTip: chunkStartTip,
      lastGuid: lastGuid,
      rewrites: rewrites,
      lineHashes: {
        ...prev.lineHashes,
        for (final e in walker.entries) e.guid: e.hash,
      },
    );
    return SyncChecked(
      state: integrity
          ? held
          : state.copyWith(
              posts: next,
              headEtag: headOk.etag,
              clearEtag: stale || headOk.etag == null,
            ),
      entries: walker.entries,
      problems: problems,
      stale: stale,
      movedTo: movedTo ?? walker.movedTo,
      manifest: manifest,
    );
  }

  /// Reads the feed list at [url] and checks it against the key bundle at
  /// its `publisher` (ANSYBL-LIST §5 step 1). Each source is checked only
  /// when it's read: its fingerprint must be the one the list gives.
  Future<ListRead> readList(Uri url) async {
    const empty = FeedListCheck(problems: [], sources: []);
    final fetched = await client.fetchBytes(url);
    if (fetched case BytesFailed(:final failure)) {
      return ListRead(url: url, check: empty, failure: failure);
    }
    if (fetched is! BytesOk) {
      return ListRead(
        url: url,
        check: const FeedListCheck(
          problems: [Problem(ProblemKind.missing, 'list', 'is missing')],
          sources: [],
        ),
      );
    }
    final list = _decode(fetched.bytes);
    final publisher = list?['publisher'];
    if (list == null || publisher is! String) {
      return ListRead(
        url: fetched.finalUrl,
        check: const FeedListCheck(
          problems: [
            Problem(ProblemKind.structure, 'list', 'has no publisher'),
          ],
          sources: [],
        ),
      );
    }
    final bundleUrl = _url(Uri.parse(publisher), 'keys.ansybl');
    final bundleFetched = await client.fetchBytes(bundleUrl);
    if (bundleFetched case BytesFailed(:final failure)) {
      return ListRead(url: fetched.finalUrl, check: empty, failure: failure);
    }
    final bundle = bundleFetched is BytesOk
        ? _decode(bundleFetched.bytes)
        : null;
    return ListRead(
      url: fetched.finalUrl,
      check: await checkFeedList11(list, bundle ?? const {}),
    );
  }

  /// Checks the move a followed feed announces, in its manifest's
  /// `moved_to` or a `moved` entry (ANSYBL-CORE §9): the old root as it is
  /// now, then the new root's key bundle and manifest, decided by
  /// [resolveMove]. When it's to be followed, the new root is read as on a
  /// first fetch, with [history]. `null` when no move is announced, or a
  /// fetch of the old root fails.
  Future<MoveChecked?> checkMove(
    FeedSync11 held, {
    int history = 100,
    DateTime? now,
  }) async {
    Future<FeedRootCheck> check(Uri root) => checkFeedRoot11(
      (path) async => (await _get(root, path))?.bytes,
      feedRoot: root,
      history: 0,
    );
    final FeedRootCheck from;
    try {
      from = await check(held.feedRoot);
    } on _Abort {
      return null;
    }
    final to = from.movedTo;
    if (to == null || from.key?.encoded != held.identity) return null;
    final FeedRootCheck target;
    try {
      target = await check(feedRootOfManifest(to));
    } on _Abort catch (e) {
      return MoveChecked(
        decision: MoveDecision(
          kind: MoveKind.move,
          to: to,
          follow: false,
          reason: "The new address couldn't be fetched",
        ),
        failure: e.result,
      );
    }
    final decision = resolveMove(from, target);
    if (!decision.follow) return MoveChecked(decision: decision);
    return switch (await follow(Uri.parse(to), history: history, now: now)) {
      final SyncChecked read => MoveChecked(decision: decision, target: read),
      final SyncFailed failed => MoveChecked(
        decision: decision,
        failure: failed,
      ),
      _ => MoveChecked(
        decision: MoveDecision(
          kind: decision.kind,
          to: to,
          follow: false,
          reason: 'The new address no longer holds the feed',
        ),
      ),
    };
  }

  /// Reads the sealed chunk [seq], older than any held: **Load older**
  /// (FTL's F5, ANSYBL-CHUNK §10.1). The index is fetched and its signature
  /// checked; the chunk must start where the index says chunk `seq - 1`
  /// ended, and end where it says this one does, so it joins on to the
  /// chain checked before. [held] is returned as it is: older entries
  /// don't move the state on.
  Future<Sync11> loadOlder(FeedSync11 held, int seq) async {
    final problems = <Problem>[];
    void fail(ProblemKind kind, String where, String message) =>
        problems.add(Problem(kind, where, message));
    SyncChecked done([List<Entry11> entries = const []]) =>
        SyncChecked(state: held, entries: entries, problems: problems);
    try {
      const indexPath = 'posts/index.ansybl';
      final key = held.key;
      final index = await _getJson(held.feedRoot, indexPath, fail);
      if (index == null) return done();
      await _verify(index, key, indexPath, fail);
      final record = _record(index, seq);
      final before = seq == 0 ? zeroHash : _record(index, seq - 1)?['tip'];
      if (seq < 0 || record == null || before is! String) {
        fail(ProblemKind.chunkIndex, indexPath, "doesn't list chunk $seq");
        return done();
      }

      final path = chunkPath('posts', seq);
      final got = await _get(held.feedRoot, path);
      if (got == null) {
        fail(ProblemKind.missing, path, 'is missing');
        return done();
      }
      final walker = ChainWalker(
        key: key,
        type: 'posts',
        fail: fail,
        held: held.posts.lineHashes,
        tip: before,
      );
      final chunk = parseChunk(got.bytes);
      final lines = walker.readable(chunk, path);
      if (lines.isEmpty) {
        fail(ProblemKind.structure, path, 'first line is not a chunk_header');
        return done();
      }
      await walker.header(lines.first, path, seq);
      final rest = lines.skip(1).toList();
      final sealLine =
          rest.isNotEmpty && rest.last.object!['type'] == 'chunk_seal'
          ? rest.removeLast()
          : null;
      final entries = <Entry11>[
        for (final line in rest) await walker.entry(line, path, seq),
      ];
      if (sealLine == null) {
        fail(ProblemKind.seal, path, "is an older chunk but isn't sealed");
      } else {
        await walker.seal(
          sealLine,
          path,
          seq,
          size: rest.isEmpty ? lines.first.end : rest.last.end,
          chunkEntries: entries,
          indexPath: indexPath,
          listed: record,
        );
      }
      return done(entries);
    } on _Abort catch (e) {
      return e.result;
    }
  }

  /// After new signed rewrite records (CHUNK §9.2): every chunk from the
  /// first rewritten on is fetched again and checked as on a first fetch.
  Future<Sync11> _reread(
    FeedSync11 held,
    Iterable<Map<String, Object?>> records,
    Map<String, Object?> index,
    DateTime now,
  ) async {
    final from = records
        .map((r) => r['from_seq'])
        .whereType<int>()
        .fold<int>(held.posts.seq, (a, b) => b < a ? b : a);
    final chunks = index['chunks'] is List
        ? (index['chunks']! as List).whereType<Map<String, Object?>>()
        : const <Map<String, Object?>>[];
    var history = held.posts.openCount;
    for (final c in chunks) {
      if (c['seq'] case final int s when s >= from) {
        history += c['count'] is int ? c['count']! as int : 0;
      }
    }
    final etags = <String, String?>{};
    final check = await checkFeedRoot11(
      (path) async {
        final got = await _get(held.feedRoot, path);
        etags[path] = got?.etag;
        return got?.bytes;
      },
      feedRoot: held.feedRoot,
      previous: {'posts': held.posts},
      // Generous: the open chunk may have grown since.
      history: history + 1,
    );
    final posts = check.feeds['posts'];
    final ok = check.ok && posts?.state != null;
    return SyncChecked(
      state: ok
          ? held.copyWith(
              posts: posts!.state,
              headEtag: etags['posts/head.ansybl'],
              clearEtag: posts.stale,
            )
          : held,
      entries: posts?.entries ?? const [],
      problems: check.problems,
      stale: posts?.stale ?? false,
      rewrittenFrom: from,
      movedTo: check.movedTo,
      manifest: check.manifest,
    );
  }

  Map<String, Object?>? _record(Map<String, Object?>? index, int seq) {
    final chunks = index?['chunks'];
    if (chunks is! List) return null;
    return chunks
        .whereType<Map<String, Object?>>()
        .where((c) => c['seq'] == seq)
        .firstOrNull;
  }

  /// The seal of the chunk held open last time, now sealed. Its first
  /// guid and timestamp were read on an earlier poll, so they are checked
  /// against the index's copy rather than the entries (CHUNK §5.3, §7).
  Future<void> _checkSeal(
    ChunkLine line,
    String path,
    int seq, {
    required ChainWalker walker,
    required int count,
    required int bytes,
    required Map<String, Object?>? index,
    required void Function(ProblemKind, String, String) fail,
  }) async {
    final seal = line.object!;
    final at = '$path:${line.number}';
    await _verify(seal, walker.key, at, fail);
    final expected = <String, Object?>{
      'seq': seq,
      'count': count,
      'bytes': bytes,
      'last_guid': walker.lastGuid,
      'tip': walker.tip,
      if (walker.entries.isNotEmpty) 'last_ts': walker.entries.last.timestamp,
    };
    for (final MapEntry(:key, :value) in expected.entries) {
      if (seal[key] != value) {
        fail(
          ProblemKind.seal,
          at,
          'seal $key is ${seal[key]}, the chunk has $value',
        );
      }
    }
    final listed = _record(index, seq);
    if (index != null) {
      if (listed == null) {
        fail(
          ProblemKind.chunkIndex,
          'posts/index.ansybl',
          "doesn't list chunk $seq",
        );
      } else {
        for (final k in const [
          'seq',
          'count',
          'bytes',
          'first_guid',
          'last_guid',
          'first_ts',
          'last_ts',
          'tip',
        ]) {
          if (listed[k] != seal[k]) {
            fail(
              ProblemKind.seal,
              'posts/index.ansybl',
              "chunk $seq $k isn't its seal's",
            );
          }
        }
      }
    }
  }

  Future<Map<String, Object?>?> _getJson(
    Uri root,
    String path,
    void Function(ProblemKind, String, String) fail,
  ) async {
    final got = await _get(root, path);
    if (got == null) {
      fail(ProblemKind.missing, path, 'is missing');
      return null;
    }
    final decoded = _decode(got.bytes);
    if (decoded == null) {
      fail(ProblemKind.structure, path, 'is not a JSON object');
    }
    return decoded;
  }

  static Map<String, Object?>? _decode(Uint8List bytes) {
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      return decoded is Map<String, Object?> ? decoded : null;
    } on FormatException {
      return null;
    }
  }

  static Future<void> _verify(
    Map<String, Object?> object,
    Ed25519PublicKey key,
    String where,
    void Function(ProblemKind, String, String) fail,
  ) async {
    switch (await verifyObject11(object, key)) {
      case SignatureStatus.valid:
        break;
      case SignatureStatus.mismatch:
        fail(ProblemKind.signature, where, "signature doesn't match");
      case SignatureStatus.malformed:
        fail(ProblemKind.malformed, where, 'signature is missing or malformed');
    }
  }
}
