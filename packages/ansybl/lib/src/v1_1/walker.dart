import '../crypto.dart';
import '../v1_0/check.dart' show SignatureStatus;
import 'check.dart';
import 'chunk.dart';
import 'hash.dart';
import 'signing.dart';

final _guid = RegExp(r'^[0-9A-Za-z_-]{1,64}$');

/// Entry types that belong only in a `private` feed (ANSYBL-CORE §6.2).
const _privateTypes = {'envelope', 'channel_message', 'channel_rekey'};

/// Walks the lines of one feed type's chunks in order, checking each
/// header, entry and seal and the chain through the entries (ANSYBL-CHUNK
/// §5, §6). It can start at the very first entry, or after the last entry a
/// reader already holds, so only new lines are checked (§10.2).
final class ChainWalker {
  ChainWalker({
    required this.key,
    required this.type,
    required this.fail,
    this.ownManifest,
    this.manifestMovedTo,
    this.held = const {},
    this.tip = zeroHash,
    this.lastGuid,
    Iterable<String> guids = const [],
  }) : guids = {...guids};

  final Ed25519PublicKey key;
  final String type;
  final void Function(ProblemKind, String, String) fail;

  /// The feed's own manifest URL: a `moved` entry pointing there is ignored
  /// (ANSYBL-CORE §9.1).
  final String? ownManifest;

  /// The manifest's `moved_to`, which a `moved` entry must equal.
  final String? manifestMovedTo;

  /// Line hashes held from an earlier check, by guid, to see a rewrite.
  final Map<String, String> held;

  /// The hash of the last entry walked: what the next `prev` must be.
  String tip;
  String? lastGuid;
  final Set<String> guids;

  /// Every entry walked, oldest first.
  final entries = <Entry11>[];

  /// Chunks where an entry held from an earlier check changed.
  final diverged = <int>{};

  String? _movedAway;

  /// Where a `moved` entry says the feed went, if it left this root.
  String? movedTo;

  /// Reports lines that aren't JSON or aren't canonical; returns the lines
  /// that are JSON objects.
  List<ChunkLine> readable(ParsedChunk chunk, String path) {
    for (final line in chunk.lines) {
      if (line.object == null) {
        fail(ProblemKind.structure, '$path:${line.number}', 'is not JSON');
      } else if (!line.canonical) {
        fail(
          ProblemKind.structure,
          '$path:${line.number}',
          'is not in canonical form',
        );
      }
    }
    return chunk.lines.where((l) => l.object != null).toList();
  }

  Future<void> _verify(String where, Map<String, Object?> object) async {
    switch (await verifyObject11(object, key)) {
      case SignatureStatus.valid:
        break;
      case SignatureStatus.mismatch:
        fail(ProblemKind.signature, where, "signature doesn't match");
      case SignatureStatus.malformed:
        fail(ProblemKind.malformed, where, 'signature is missing or malformed');
    }
  }

  /// A chunk's header line (ANSYBL-CHUNK §5.1): its `prev_chunk_tip` must
  /// be the hash of the entry before the chunk.
  Future<void> header(ChunkLine line, String path, int seq) async {
    final header = line.object!;
    final at = '$path:${line.number}';
    if (header['type'] != 'chunk_header') {
      fail(ProblemKind.structure, path, 'first line is not a chunk_header');
      return;
    }
    await _verify(at, header);
    if (header['seq'] != seq) {
      fail(ProblemKind.structure, at, 'seq is ${header['seq']}');
    }
    if (header['feed'] != type) {
      fail(ProblemKind.structure, at, 'feed is ${header['feed']}');
    }
    if (header['prev_chunk_tip'] != tip) {
      fail(
        ProblemKind.chain,
        at,
        "prev_chunk_tip isn't the previous chunk's tip",
      );
    }
  }

  /// One entry line (ANSYBL-CHUNK §5.2, §6).
  Future<Entry11> entry(ChunkLine line, String path, int seq) async {
    final entry = line.object!;
    final at = '$path:${line.number}';
    final guid = entry['guid'];
    if (guid is! String || !_guid.hasMatch(guid)) {
      fail(ProblemKind.structure, at, 'has no valid guid');
    }
    final g = guid is String ? guid : '';
    final status = await verifyObject11(entry, key);
    switch (status) {
      case SignatureStatus.valid:
        break;
      case SignatureStatus.mismatch:
        fail(ProblemKind.signature, at, "signature doesn't match");
      case SignatureStatus.malformed:
        fail(ProblemKind.malformed, at, 'signature is missing or malformed');
    }
    if (entry['prev'] != tip) {
      fail(ProblemKind.chain, at, "prev isn't the hash of the entry before it");
    }
    final last = lastGuid;
    if (guids.contains(g)) {
      fail(ProblemKind.structure, at, 'guid $g appears twice');
    } else if (last != null && g.compareTo(last) <= 0) {
      fail(ProblemKind.structure, at, "guid doesn't sort after the one before");
    }
    if (_movedAway != null) {
      fail(
        ProblemKind.structure,
        at,
        'comes after the move announced at $_movedAway',
      );
    }

    final EntryKind kind;
    switch (entry['type']) {
      case null:
        kind = EntryKind.item;
      case 'redaction':
        kind = EntryKind.redaction;
        if (!guids.contains(entry['target'])) {
          fail(
            ProblemKind.structure,
            at,
            "target isn't an earlier entry of this feed",
          );
        }
      case 'redacted':
        kind = EntryKind.redacted;
      case 'moved':
        kind = EntryKind.moved;
        final to = entry['moved_to'];
        if (to is! String) {
          fail(ProblemKind.structure, at, 'moved_to is not a URL');
        } else if (to != ownManifest) {
          _movedAway = at;
          movedTo ??= to;
          if (manifestMovedTo != to) {
            fail(
              ProblemKind.structure,
              at,
              "moved_to isn't the manifest's moved_to",
            );
          }
        }
      case final String t when _privateTypes.contains(t):
        kind = EntryKind.unknown;
        fail(ProblemKind.structure, at, 'type $t belongs in private only');
      default:
        kind = EntryKind.unknown;
    }

    final hash = line.hash;
    if (held[g] case final h? when h != hash) diverged.add(seq);
    final checked = Entry11(
      raw: entry,
      guid: g,
      kind: kind,
      status: status,
      hash: hash,
      seq: seq,
      line: line.number,
    );
    entries.add(checked);
    guids.add(g);
    lastGuid = g;
    tip = hash;
    return checked;
  }

  /// A sealed chunk's seal line (ANSYBL-CHUNK §5.3), against the chunk's
  /// entries and, if given, the index's copy of it (§7). [size] is the
  /// chunk's length before the seal; [chunkEntries] its entries.
  Future<void> seal(
    ChunkLine line,
    String path,
    int seq, {
    required int size,
    required List<Entry11> chunkEntries,
    required String indexPath,
    Map<String, Object?>? listed,
    bool indexKnown = true,
  }) async {
    final seal = line.object!;
    final at = '$path:${line.number}';
    await _verify(at, seal);
    final expected = <String, Object?>{
      'seq': seq,
      'count': chunkEntries.length,
      'bytes': size,
      'first_guid': chunkEntries.firstOrNull?.guid,
      'last_guid': chunkEntries.lastOrNull?.guid,
      'first_ts': chunkEntries.firstOrNull?.timestamp,
      'last_ts': chunkEntries.lastOrNull?.timestamp,
      'tip': tip,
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
    if (!indexKnown) return;
    if (listed == null) {
      fail(ProblemKind.chunkIndex, indexPath, "doesn't list chunk $seq");
    } else {
      for (final k in expected.keys) {
        if (listed[k] != seal[k]) {
          fail(ProblemKind.seal, indexPath, "chunk $seq $k isn't its seal's");
        }
      }
    }
  }
}
