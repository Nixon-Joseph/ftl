import 'dart:io';

import 'package:ansybl/ansybl.dart';
import 'package:http/http.dart' as http;

/// The identity of the spec's example feed, and its feed root.
const exampleHex =
    '6c31041268f471609c79f5f2dbcc38e4a4ab2f4d416109a4e09fcf50fd0f0062';
final exampleRoot = Uri.parse('https://example.com/feeds/$exampleHex');

/// The package's 1.1 test feeds, made by the spec's reference code.
const fixtures11 = '../packages/ansybl/test/fixtures/1.1';

/// Answers requests under [exampleRoot] from the fixture folder [dir] (as
/// `expected.json` names it, under [fixtures11]), as a host would: ETags,
/// 304s and byte ranges. `null` for any other address.
http.Response? serve11(String dir, http.BaseRequest request) {
  final url = '${request.url}';
  final prefix = '$exampleRoot/';
  if (!url.startsWith(prefix)) return null;
  final file = File('$fixtures11/$dir/${url.substring(prefix.length)}');
  if (!file.existsSync()) return http.Response('not found', 404);
  final bytes = file.readAsBytesSync();
  final etag = '"${blake3Hash(bytes).substring(3, 19)}"';
  if (request.headers['If-None-Match'] == etag) {
    return http.Response('', 304, headers: {'etag': etag});
  }
  final range = request.headers['Range'];
  if (range != null) {
    final from = int.parse(RegExp(r'^bytes=(\d+)-$').firstMatch(range)![1]!);
    if (from >= bytes.length) return http.Response('', 416);
    return http.Response.bytes(
      bytes.sublist(from),
      206,
      headers: {'etag': etag},
    );
  }
  return http.Response.bytes(bytes, 200, headers: {'etag': etag});
}
