import 'package:hashlib/hashlib.dart' show blake3;

import '../canonical_json.dart';
import '../crypto.dart';

/// "Nothing precedes this": the `prev` of a feed's first entry, the
/// `prev_chunk_tip` of chunk 0 and the `tip` of an empty feed
/// (ANSYBL-CORE §3.2).
const zeroHash =
    'b3:0000000000000000000000000000000000000000000000000000000000000000';

/// BLAKE3-256 of [bytes], written `b3:` + 64 lowercase hex digits
/// (ANSYBL-CORE §3.1, §4.4).
String blake3Hash(List<int> bytes) =>
    '$blake3Prefix${blake3.convert(bytes).hex()}';

/// The line hash of a chunk line, or the document hash of a document such
/// as the index: BLAKE3 of its canonical bytes, `signature` included
/// (ANSYBL-CORE §4.4).
///
/// Throws [CanonicalJsonException] for a value RFC 8785 can't canonicalize.
String objectHash(Object? value) => blake3Hash(canonicalJsonBytes(value));

final _hashPattern = RegExp(r'^b3:[0-9a-f]{64}$');

/// Whether [value] is a hash as Ansybl writes one: `b3:` + 64 lowercase hex
/// digits.
bool isHash(Object? value) => value is String && _hashPattern.hasMatch(value);

/// The fingerprint's 64 hex digits, the last path segment of its feed root
/// (ANSYBL-CORE §5).
String fingerprintHex(String fingerprint) =>
    fingerprint.startsWith(blake3Prefix)
    ? fingerprint.substring(blake3Prefix.length)
    : fingerprint;

/// The last non-empty path segment of a feed root URL, which must be its
/// fingerprint's hex (ANSYBL-CORE §5); `null` if it has none.
String? feedRootSegment(Uri feedRoot) {
  final segments = feedRoot.pathSegments.where((s) => s.isNotEmpty);
  return segments.isEmpty ? null : segments.last;
}

/// Whether [feedRoot] ends with [fingerprint]'s hex (ANSYBL-CORE §5).
bool feedRootMatches(String feedRoot, String fingerprint) {
  final uri = Uri.tryParse(feedRoot);
  return uri != null && feedRootSegment(uri) == fingerprintHex(fingerprint);
}
