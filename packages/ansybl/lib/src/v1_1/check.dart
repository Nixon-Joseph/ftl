import 'dart:convert';
import 'dart:typed_data';

import '../crypto.dart';
import '../v1_0/check.dart' show SignatureStatus;
import 'chunk.dart';
import 'hash.dart';
import 'list.dart';
import 'signing.dart';
import 'walker.dart';

/// Reads one file of a feed root, by its path under the root (such as
/// `posts/head.ansybl`); `null` if there is none.
typedef FeedFiles = Future<Uint8List?> Function(String path);

/// What kind of problem a check found. Every kind is an integrity problem
/// the person is told about; none is repaired silently (ANSYBL-CHUNK §13).
enum ProblemKind {
  /// A file the feed needs isn't there.
  missing,

  /// A document or line that isn't what the format says: not JSON, not
  /// canonical, a required member missing or of the wrong kind, guids out
  /// of order, entries after a move.
  structure,

  /// A key, signature or hash that isn't well formed: a publisher's
  /// mistake, never reported as a changed signature (ANSYBL-CORE §3.1).
  malformed,

  /// A well-formed signature that doesn't match: changed since it was
  /// signed.
  signature,

  /// The key bundle, manifest and feed root don't agree on the identity
  /// (ANSYBL-CORE §5).
  fingerprint,

  /// An entry's `prev`, or a chunk header's `prev_chunk_tip`, isn't the
  /// hash of the entry before it: an entry dropped, reordered or changed
  /// (ANSYBL-CHUNK §6).
  chain,

  /// The head's `tip` isn't the hash of the last entry.
  tip,

  /// The head's `open_count` or `total_count` doesn't match the entries.
  counts,

  /// A seal, or the index's copy of one, doesn't match its chunk.
  seal,

  /// The head's `index_tip` isn't the index's hash, or the index doesn't
  /// list every sealed chunk.
  chunkIndex,

  /// The head's `seq` or `total_count` went down since the last check: the
  /// feed is compromised (ANSYBL-CHUNK §4).
  regression,

  /// Entries held from an earlier check changed without a signed rewrite
  /// record in the index (ANSYBL-CHUNK §9.2).
  rewrite,
}

/// One problem found by a check.
final class Problem {
  const Problem(this.kind, this.where, this.message);

  final ProblemKind kind;

  /// The file, and line if any, such as `posts/chunk/000001.ansybl:4`.
  final String where;

  /// What's wrong, in plain words.
  final String message;

  @override
  String toString() => '$where: $message (${kind.name})';
}

/// What an entry is (ANSYBL-CORE §6.1).
enum EntryKind {
  /// A content item: a 1.0 item with `guid` and `prev` (ANSYBL-CORE §7.2).
  item,

  /// A tombstone withdrawing an earlier entry (ANSYBL-CHUNK §9.1).
  redaction,

  /// The placeholder a hard redaction leaves (ANSYBL-CHUNK §9.2).
  redacted,

  /// The feed has moved or its identity rotated (ANSYBL-CORE §9.1).
  moved,

  /// A type this version doesn't know: checked and chained, then skipped
  /// (ANSYBL-CORE §6.1).
  unknown,
}

/// One entry of a feed type, checked.
final class Entry11 {
  const Entry11({
    required this.raw,
    required this.guid,
    required this.kind,
    required this.status,
    required this.hash,
    required this.seq,
    required this.line,
  });

  /// The entry exactly as decoded.
  final Map<String, Object?> raw;

  final String guid;
  final EntryKind kind;

  /// Whether its signature matches the feed's identity key.
  final SignatureStatus status;

  /// Its line hash (ANSYBL-CORE §4.4).
  final String hash;

  /// The chunk it's in, and its line number there.
  final int seq;
  final int line;

  /// The entry timestamp: `date_published` for an item, `created_at` for
  /// any other entry (ANSYBL-CORE §7.1).
  String? get timestamp =>
      (kind == EntryKind.item ? raw['date_published'] : raw['created_at'])
          as String?;

  /// For a tombstone, the guid of the entry it withdraws.
  String? get target => raw['target'] as String?;

  /// For a `moved` entry, the URL of the new manifest.
  String? get movedTo => raw['moved_to'] as String?;
}

/// What a reader keeps of a feed type between checks, to see a rollback or
/// a rewrite (ANSYBL-CHUNK §4, §9.2) and to fetch only what's new (§10.2).
final class FeedTypeState {
  const FeedTypeState({
    required this.seq,
    required this.totalCount,
    required this.tip,
    required this.openBytes,
    required this.openCount,
    required this.openTip,
    required this.chunkStartTip,
    required this.indexTip,
    required this.rewrites,
    required this.lineHashes,
    this.lastGuid,
  });

  /// The head's `seq`, `tip` and `index_tip`.
  final int seq;

  /// Entries held across the feed, up to the head's `open_bytes`: the
  /// head's `total_count` once everything checks out, fewer after a stale
  /// open chunk. A later `total_count` below it is a rollback.
  final int totalCount;
  final String tip;
  final String indexTip;

  /// How many bytes of the open chunk are held and verified, how many
  /// entries they hold, and the hash of the last of them: where an appended
  /// range must continue (CHUNK §8.1).
  final int openBytes;
  final int openCount;
  final String openTip;

  /// The open chunk's `prev_chunk_tip`, to check it again whole.
  final String chunkStartTip;

  /// The guid of the last entry held, which the next must sort after.
  final String? lastGuid;

  /// How many of the index's rewrite records have been applied.
  final int rewrites;

  /// The line hash of every entry held, by guid.
  final Map<String, String> lineHashes;

  Map<String, Object?> toJson() => {
    'seq': seq,
    'total_count': totalCount,
    'tip': tip,
    'index_tip': indexTip,
    'open_bytes': openBytes,
    'open_count': openCount,
    'open_tip': openTip,
    'chunk_start_tip': chunkStartTip,
    'last_guid': ?lastGuid,
    'rewrites': rewrites,
    'line_hashes': lineHashes,
  };

  static FeedTypeState fromJson(Map<String, Object?> json) => FeedTypeState(
    seq: json['seq']! as int,
    totalCount: json['total_count']! as int,
    tip: json['tip']! as String,
    indexTip: json['index_tip']! as String,
    openBytes: json['open_bytes']! as int,
    openCount: json['open_count']! as int,
    openTip: json['open_tip']! as String,
    chunkStartTip: json['chunk_start_tip']! as String,
    lastGuid: json['last_guid'] as String?,
    rewrites: json['rewrites']! as int,
    lineHashes: (json['line_hashes']! as Map).cast<String, String>(),
  );
}

/// One feed type of a checked feed root.
final class FeedTypeCheck {
  const FeedTypeCheck({
    required this.type,
    required this.entries,
    required this.stale,
    this.state,
  });

  final String type;

  /// Every entry, oldest first, including control entries.
  final List<Entry11> entries;

  /// The open chunk served was older than the head that pointed to it: a
  /// stale cache to retry later, not a failure (ANSYBL-CHUNK §8.1).
  final bool stale;

  /// What to keep for the next check; `null` if the head couldn't be read.
  final FeedTypeState? state;
}

/// The result of checking a 1.1 feed root.
final class FeedRootCheck {
  const FeedRootCheck({
    required this.feedRoot,
    required this.problems,
    required this.feeds,
    this.lists = const {},
    this.key,
    this.bundle,
    this.manifest,
    this.movedTo,
  });

  /// Where the feed root was read from.
  final Uri feedRoot;

  /// Everything wrong, in the order found. Empty: the feed checks out.
  final List<Problem> problems;

  /// Checked feed types, by name.
  final Map<String, FeedTypeCheck> feeds;

  /// The publisher's public feed lists, by name, as the manifest's `lists`
  /// names them (ANSYBL-LIST §3.1).
  final Map<String, FeedListCheck> lists;

  /// The identity key from the key bundle, if it's well formed.
  final Ed25519PublicKey? key;

  /// The key bundle and manifest as decoded.
  final Map<String, Object?>? bundle;
  final Map<String, Object?>? manifest;

  /// Where the feed says it has moved: the manifest's `moved_to`, or a
  /// `moved` entry pointing at another manifest (ANSYBL-CORE §9). Follow it
  /// only as `resolveMove` allows.
  final String? movedTo;

  /// The identity's fingerprint, computed from the key.
  String? get fingerprint => key?.fingerprint;

  bool get ok => problems.isEmpty;

  /// Whether any feed type was served from a stale cache.
  bool get stale => feeds.values.any((f) => f.stale);
}

/// Checks a 1.1 feed root read whole: the key bundle and fingerprint, the
/// manifest, and for each feed type FTL reads ([types]), the head, the
/// index, every chunk from the first, every signature and the chain
/// (ANSYBL-CHUNK §10.1, §13).
///
/// [feedRoot] is where the root was read from: its last path segment must
/// be the fingerprint's hex. [previous] is what an earlier check of the
/// same feed kept, by feed type, so a rollback or an unrecorded rewrite
/// shows (ANSYBL-CHUNK §4, §9.2).
///
/// With [history], only the newest chunks holding at least that many
/// entries are read, by the index's counts: trust comes from the signed
/// head and extends back from there (CHUNK §10.4), and the first chunk read
/// must chain to the index's record of the chunk before it.
///
/// Never throws for anything a feed contains: every fault is a [Problem].
Future<FeedRootCheck> checkFeedRoot11(
  FeedFiles files, {
  required Uri feedRoot,
  Map<String, FeedTypeState> previous = const {},
  Set<String> types = const {'posts'},
  int? history,
}) async {
  final problems = <Problem>[];
  void fail(ProblemKind kind, String where, String message) =>
      problems.add(Problem(kind, where, message));

  Future<Map<String, Object?>?> loadJson(String path) async {
    final bytes = await files(path);
    if (bytes == null) {
      fail(ProblemKind.missing, path, 'is missing');
      return null;
    }
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is Map<String, Object?>) return decoded;
      fail(ProblemKind.structure, path, 'is not a JSON object');
    } on FormatException {
      fail(ProblemKind.structure, path, 'is not JSON');
    }
    return null;
  }

  FeedRootCheck result({
    Ed25519PublicKey? key,
    Map<String, Object?>? bundle,
    Map<String, Object?>? manifest,
    Map<String, FeedTypeCheck> feeds = const {},
    Map<String, FeedListCheck> lists = const {},
    String? movedTo,
  }) => FeedRootCheck(
    feedRoot: feedRoot,
    problems: problems,
    feeds: feeds,
    lists: lists,
    key: key,
    bundle: bundle,
    manifest: manifest,
    movedTo: movedTo,
  );

  // 1. Key bundle, fingerprint and manifest (CHUNK §10.1 step 1, CORE §5).
  final bundle = await loadJson('keys.ansybl');
  final manifest = await loadJson('feed.ansybl');
  if (bundle == null || manifest == null) {
    return result(bundle: bundle, manifest: manifest);
  }
  if (bundle['type'] != 'key_bundle') {
    fail(ProblemKind.structure, 'keys.ansybl', 'is not a key_bundle');
  }
  if (manifest['type'] != 'feed_manifest') {
    fail(ProblemKind.structure, 'feed.ansybl', 'is not a feed_manifest');
  }

  final Ed25519PublicKey key;
  final identity = bundle['identity'];
  if (identity is! String) {
    fail(ProblemKind.structure, 'keys.ansybl', 'has no identity key');
    return result(bundle: bundle, manifest: manifest);
  }
  try {
    key = Ed25519PublicKey.parse(identity);
  } on MalformedValueException catch (e) {
    fail(ProblemKind.malformed, 'keys.ansybl', 'identity: ${e.message}');
    return result(bundle: bundle, manifest: manifest);
  }

  Future<void> verify(String where, Map<String, Object?> object) async {
    switch (await verifyObject11(object, key)) {
      case SignatureStatus.valid:
        break;
      case SignatureStatus.mismatch:
        fail(ProblemKind.signature, where, "signature doesn't match");
      case SignatureStatus.malformed:
        fail(ProblemKind.malformed, where, 'signature is missing or malformed');
    }
  }

  await verify('keys.ansybl', bundle);
  await verify('feed.ansybl', manifest);

  final fingerprint = key.fingerprint;
  if (bundle['fingerprint'] != fingerprint) {
    fail(
      ProblemKind.fingerprint,
      'keys.ansybl',
      'fingerprint is not BLAKE3 of the identity key',
    );
  }
  if (manifest['fingerprint'] != fingerprint) {
    fail(
      ProblemKind.fingerprint,
      'feed.ansybl',
      "fingerprint isn't the key bundle's",
    );
  }
  final declaredRoot = manifest['feed_root'];
  if (declaredRoot is! String || !feedRootMatches(declaredRoot, fingerprint)) {
    fail(
      ProblemKind.fingerprint,
      'feed.ansybl',
      "feed_root doesn't end with the fingerprint's hex",
    );
  }
  if (feedRootSegment(feedRoot) != fingerprintHex(fingerprint)) {
    fail(
      ProblemKind.fingerprint,
      'feed root',
      "the address it was read from doesn't end with the fingerprint's hex",
    );
  }

  // Where the feed says it moved (CORE §9).
  final ownManifest = declaredRoot is String
      ? '${_trimSlash(declaredRoot)}/feed.ansybl'
      : null;
  var movedTo = manifest['moved_to'] is String
      ? manifest['moved_to']! as String
      : null;
  if (manifest.containsKey('moved_to') && movedTo == null) {
    fail(ProblemKind.structure, 'feed.ansybl', 'moved_to is not a URL');
  }

  // 2. Public feed lists (ANSYBL-LIST §3.1).
  final lists = <String, FeedListCheck>{};
  final listNames = manifest['lists'];
  for (final name
      in listNames is List ? listNames.whereType<String>() : const <String>[]) {
    final path = 'lists/$name.ansybl';
    final list = await loadJson(path);
    if (list == null) continue;
    final checked = await checkFeedList11(list, bundle, where: path);
    problems.addAll(checked.problems);
    if (checked.publisher != declaredRoot) {
      fail(
        ProblemKind.structure,
        path,
        "publisher isn't the feed root it's served under",
      );
    }
    if (checked.unlisted) {
      fail(
        ProblemKind.structure,
        path,
        'is named in the manifest but marked unlisted',
      );
    }
    lists[name] = checked;
  }

  // 3. Each feed type.
  final declaredFeeds = manifest['feeds'] is List
      ? (manifest['feeds']! as List).whereType<String>().toSet()
      : <String>{};
  if (manifest['feeds'] is! List) {
    fail(ProblemKind.structure, 'feed.ansybl', 'has no feeds list');
  }
  final feeds = <String, FeedTypeCheck>{};
  for (final type in types.where(declaredFeeds.contains)) {
    final checked = await _checkFeedType(
      type,
      files,
      loadJson,
      fail,
      verify,
      key: key,
      ownManifest: ownManifest,
      manifestMovedTo: movedTo,
      previous: previous[type],
      problemCount: () => problems.length,
      history: history,
    );
    feeds[type] = checked.feed;
    movedTo ??= checked.movedTo;
  }

  return result(
    key: key,
    bundle: bundle,
    manifest: manifest,
    feeds: feeds,
    lists: lists,
    movedTo: movedTo,
  );
}

String _trimSlash(String url) =>
    url.endsWith('/') ? url.substring(0, url.length - 1) : url;

bool _isCount(Object? v) => v is int && v >= 0;

Future<({FeedTypeCheck feed, String? movedTo})> _checkFeedType(
  String type,
  FeedFiles files,
  Future<Map<String, Object?>?> Function(String) loadJson,
  void Function(ProblemKind, String, String) fail,
  Future<void> Function(String, Map<String, Object?>) verify, {
  required Ed25519PublicKey key,
  required String? ownManifest,
  required String? manifestMovedTo,
  required FeedTypeState? previous,
  required int Function() problemCount,
  int? history,
}) async {
  final headPath = '$type/head.ansybl';
  final indexPath = '$type/index.ansybl';
  final head = await loadJson(headPath);
  final index = await loadJson(indexPath);
  const none = FeedTypeCheck(type: '', entries: [], stale: false);
  if (head == null || index == null) {
    return (feed: none, movedTo: null);
  }

  await verify(headPath, head);
  await verify(indexPath, index);
  if (head['type'] != 'feed_head') {
    fail(ProblemKind.structure, headPath, 'is not a feed_head');
  }
  if (index['type'] != 'chunk_index') {
    fail(ProblemKind.structure, indexPath, 'is not a chunk_index');
  }
  if (head['feed'] != type) {
    fail(ProblemKind.structure, headPath, 'feed is ${head['feed']}');
  }
  if (index['feed'] != type) {
    fail(ProblemKind.structure, indexPath, 'feed is ${index['feed']}');
  }
  final seq = head['seq'];
  final openBytes = head['open_bytes'];
  final openCount = head['open_count'];
  final totalCount = head['total_count'];
  final headTip = head['tip'];
  final indexTip = head['index_tip'];
  if (seq is! int ||
      seq < 0 ||
      !_isCount(openBytes) ||
      !_isCount(openCount) ||
      !_isCount(totalCount) ||
      !isHash(headTip) ||
      !isHash(indexTip)) {
    fail(
      ProblemKind.structure,
      headPath,
      'is missing seq, open_bytes, open_count, total_count, tip or index_tip',
    );
    return (feed: none, movedTo: null);
  }

  // The index (CHUNK §7).
  final indexChunks = index['chunks'] is List
      ? (index['chunks']! as List).whereType<Map<String, Object?>>().toList()
      : <Map<String, Object?>>[];
  if (index['chunks'] is! List) {
    fail(ProblemKind.structure, indexPath, 'has no chunks list');
  }
  final rewrites = index['rewrites'] is List
      ? (index['rewrites']! as List).whereType<Map<String, Object?>>().toList()
      : <Map<String, Object?>>[];
  try {
    if (objectHash(index) != indexTip) {
      fail(
        ProblemKind.chunkIndex,
        headPath,
        "index_tip isn't the hash of index.ansybl",
      );
    }
  } on Object {
    fail(ProblemKind.structure, indexPath, "can't be canonicalized");
  }
  if (indexChunks.length != seq) {
    fail(
      ProblemKind.chunkIndex,
      indexPath,
      'lists ${indexChunks.length} sealed chunks; the head implies $seq',
    );
  }

  // Rollback (CHUNK §4).
  if (previous != null) {
    if (seq < previous.seq) {
      fail(
        ProblemKind.regression,
        headPath,
        'seq went down from ${previous.seq} to $seq',
      );
    }
    if ((totalCount as int) < previous.totalCount) {
      fail(
        ProblemKind.regression,
        headPath,
        'total_count went down from ${previous.totalCount} to $totalCount',
      );
    }
  }

  // Every chunk, from the first or, with history, from the newest that
  // hold enough entries (CHUNK §5, §6, §10.4).
  var from = 0;
  var skipped = 0;
  if (history != null) {
    var have = openCount as int;
    from = seq;
    while (from > 0 && have < history) {
      final record = indexChunks.where((c) => c['seq'] == from - 1).firstOrNull;
      final count = record?['count'];
      if (record == null || count is! int || !isHash(record['tip'])) break;
      have += count;
      from--;
    }
    for (final c in indexChunks) {
      if (c['seq'] case final int s when s < from) {
        skipped += c['count'] is int ? c['count']! as int : 0;
      }
    }
  }
  final walker = ChainWalker(
    key: key,
    type: type,
    fail: fail,
    ownManifest: ownManifest,
    manifestMovedTo: manifestMovedTo,
    held: previous?.lineHashes ?? const {},
    tip: from == 0
        ? zeroHash
        : indexChunks.firstWhere((c) => c['seq'] == from - 1)['tip']! as String,
  );
  var stale = false;
  // What the open chunk holds up to the head's open_bytes, which is what
  // the head's tip and counts vouch for (CHUNK §8.1).
  var heldOpenBytes = 0;
  var tipAtHead = zeroHash;
  var chunkStartTip = zeroHash;
  var countAtHead = 0;
  var entriesBeforeOpen = 0;
  String? lastGuidAtHead;

  for (var s = from; s <= seq; s++) {
    final path = chunkPath(type, s);
    final bytes = await files(path);
    if (bytes == null) {
      fail(ProblemKind.missing, path, 'is missing');
      break;
    }
    final before = problemCount();
    final chunk = parseChunk(bytes);
    if (chunk.trailing > 0) {
      fail(ProblemKind.structure, path, 'last line is not LF-terminated');
    }
    final lines = walker.readable(chunk, path);
    if (lines.isEmpty) {
      fail(ProblemKind.structure, path, 'first line is not a chunk_header');
      continue;
    }
    final isOpen = s == seq;
    if (isOpen) {
      chunkStartTip = walker.tip;
      tipAtHead = walker.tip;
      lastGuidAtHead = walker.lastGuid;
      entriesBeforeOpen = skipped + walker.entries.length;
      heldOpenBytes = lines.first.end;
    }
    await walker.header(lines.first, path, s);
    if (lines.first.object!['type'] != 'chunk_header') continue;

    final rest = lines.skip(1).toList();
    final sealLine =
        rest.isNotEmpty && rest.last.object!['type'] == 'chunk_seal'
        ? rest.removeLast()
        : null;

    final chunkEntries = <Entry11>[];
    for (final line in rest) {
      chunkEntries.add(await walker.entry(line, path, s));
      if (isOpen && line.end <= (openBytes as int)) {
        tipAtHead = walker.tip;
        lastGuidAtHead = walker.lastGuid;
        countAtHead++;
        heldOpenBytes = line.end;
      }
    }

    final size = rest.isEmpty ? lines.first.end : rest.last.end;
    if (!isOpen) {
      // A sealed chunk (CHUNK §5.3, §7).
      if (sealLine == null) {
        fail(
          ProblemKind.seal,
          path,
          "is before the open chunk but isn't sealed",
        );
        continue;
      }
      await walker.seal(
        sealLine,
        path,
        s,
        size: size,
        chunkEntries: chunkEntries,
        indexPath: indexPath,
        listed: indexChunks.where((c) => c['seq'] == s).firstOrNull,
      );
    } else {
      // The open chunk (CHUNK §4, §8.1).
      if (sealLine != null) {
        fail(ProblemKind.structure, path, 'is the open chunk but has a seal');
      }
      final length = chunk.length;
      if (length < (openBytes as int)) {
        // Shorter than the head says: if every line it holds verifies,
        // it's a stale cache to retry later (CHUNK §8.1).
        if (problemCount() == before) stale = true;
      } else if (length > openBytes &&
          !chunk.lines.any((l) => l.end == openBytes)) {
        fail(
          ProblemKind.counts,
          headPath,
          'open_bytes $openBytes is not the end of a line',
        );
      }
    }
  }
  final entries = walker.entries;
  final divergedChunks = walker.diverged;
  final movedTo = walker.movedTo;

  if (!stale) {
    if (tipAtHead != headTip) {
      fail(ProblemKind.tip, headPath, "tip isn't the hash of the last entry");
    }
    if (countAtHead != openCount) {
      fail(
        ProblemKind.counts,
        headPath,
        'open_count is $openCount; the open chunk has $countAtHead',
      );
    }
    final total = entriesBeforeOpen + countAtHead;
    if (total != totalCount) {
      fail(
        ProblemKind.counts,
        headPath,
        'total_count is $totalCount; the feed has $total',
      );
    }
  }

  // A rewrite must be covered by a signed record that is new since the
  // last check (CHUNK §9.2).
  if (divergedChunks.isNotEmpty) {
    final fresh = rewrites.skip(previous?.rewrites ?? 0);
    final from = fresh
        .map((r) => r['from_seq'])
        .whereType<int>()
        .fold<int?>(null, (a, b) => a == null || b < a ? b : a);
    final unexplained = divergedChunks.where((s) => from == null || s < from);
    if (unexplained.isNotEmpty) {
      fail(
        ProblemKind.rewrite,
        indexPath,
        'entries held from chunk ${unexplained.first} changed without a rewrite record',
      );
    }
  }

  final state = FeedTypeState(
    seq: seq,
    totalCount: entriesBeforeOpen + countAtHead,
    tip: headTip as String,
    indexTip: indexTip as String,
    openBytes: heldOpenBytes,
    openCount: countAtHead,
    openTip: tipAtHead,
    chunkStartTip: chunkStartTip,
    lastGuid: lastGuidAtHead,
    rewrites: rewrites.length,
    lineHashes: {for (final e in entries) e.guid: e.hash},
  );
  return (
    feed: FeedTypeCheck(
      type: type,
      entries: entries,
      stale: stale,
      state: state,
    ),
    movedTo: movedTo,
  );
}
