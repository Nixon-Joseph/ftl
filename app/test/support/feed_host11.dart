import 'dart:convert';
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

/// The 1.1 demo feeds, and where they're served (`demo/README.md`).
const demoBase =
    'https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1';

/// The address of the demo [name] in `demo/1.1/addresses.json`.
String demoAddress(String name) =>
    (jsonDecode(File('../demo/1.1/addresses.json').readAsStringSync())
            as Map)[name]
        as String;

/// Answers requests for the demo feeds; `null` for any other address.
http.Response? serveDemo(http.BaseRequest request) {
  final url = '${request.url}';
  if (!url.startsWith('$demoBase/')) return null;
  final file = File('../demo/1.1/${url.substring(demoBase.length + 1)}');
  return file.existsSync()
      ? http.Response.bytes(file.readAsBytesSync(), 200)
      : http.Response('not found', 404);
}

/// Serves a move fixture's two steps as two hosts would: the old feed root
/// (step 1) at example.com, and every other root from step 2, wherever it
/// lives: a move to new.example, or a rotation to another identity.
http.Response serveMove11(String fixture, http.BaseRequest request) {
  final url = request.url;
  final segments = url.pathSegments;
  final i = segments.indexOf('feeds');
  if (i < 0 || i + 1 >= segments.length) return http.Response('', 404);
  final hex = segments[i + 1];
  final rest = segments.skip(i + 2).join('/');
  final step =
      url.host == 'example.com' &&
          Directory('$fixtures11/$fixture/1/$hex').existsSync()
      ? '1'
      : '2';
  final file = File('$fixtures11/$fixture/$step/$hex/$rest');
  if (!file.existsSync()) return http.Response('not found', 404);
  return http.Response.bytes(file.readAsBytesSync(), 200);
}
