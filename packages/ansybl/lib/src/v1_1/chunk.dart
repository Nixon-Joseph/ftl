import 'dart:convert';
import 'dart:typed_data';

import '../canonical_json.dart';
import 'hash.dart';

/// One complete line of a chunk (ANSYBL-CHUNK §5).
final class ChunkLine {
  const ChunkLine({
    required this.number,
    required this.text,
    required this.end,
    this.object,
    this.canonical = false,
  });

  /// The line's number in the chunk, from 1.
  final int number;

  /// The line as written, without its LF.
  final String text;

  /// The byte offset just after the line's LF: the chunk length up to and
  /// including this line (what `open_bytes` and a seal's `bytes` count).
  final int end;

  /// The line decoded, if it's a JSON object.
  final Map<String, Object?>? object;

  /// Whether the line is written in canonical form, as every line must be
  /// (ANSYBL-CHUNK §5).
  final bool canonical;

  /// The line hash (ANSYBL-CORE §4.4): BLAKE3 of the canonical bytes. For a
  /// canonical line, also the hash of the bytes as stored.
  String get hash => objectHash(object);
}

/// A chunk split into lines.
final class ParsedChunk {
  const ParsedChunk(this.lines, this.length, this.trailing);

  /// Every LF-terminated line.
  final List<ChunkLine> lines;

  /// The chunk's length in bytes.
  final int length;

  /// Bytes after the last LF: an unterminated last line, which a whole
  /// chunk must not have (ANSYBL-CHUNK §5), and which an appended range
  /// may end with while the publisher is writing.
  final int trailing;
}

/// Splits [bytes] into lines, decoding each as JSON. [offset] is where
/// [bytes] start in the chunk, for a range fetched from the middle of one,
/// and [firstLine] is the number of the line that starts there.
ParsedChunk parseChunk(Uint8List bytes, {int offset = 0, int firstLine = 1}) {
  final lines = <ChunkLine>[];
  var start = 0;
  for (var i = 0; i < bytes.length; i++) {
    if (bytes[i] != 0x0A) continue;
    final String text;
    try {
      text = utf8.decode(Uint8List.sublistView(bytes, start, i));
    } on FormatException {
      lines.add(
        ChunkLine(
          number: firstLine + lines.length,
          text: '',
          end: offset + i + 1,
        ),
      );
      start = i + 1;
      continue;
    }
    Map<String, Object?>? object;
    var canonical = false;
    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, Object?>) {
        object = decoded;
        canonical = canonicalJson(decoded) == text;
      }
    } on FormatException {
      // Not JSON: object stays null.
    } on CanonicalJsonException {
      object = null;
    }
    lines.add(
      ChunkLine(
        number: firstLine + lines.length,
        text: text,
        end: offset + i + 1,
        object: object,
        canonical: canonical,
      ),
    );
    start = i + 1;
  }
  return ParsedChunk(lines, offset + bytes.length, bytes.length - start);
}

/// The path of chunk [seq] of feed type [type] under a feed root: the
/// number zero-padded to at least six digits (ANSYBL-CORE §5.1).
String chunkPath(String type, int seq) =>
    '$type/chunk/${seq.toString().padLeft(6, '0')}.ansybl';
