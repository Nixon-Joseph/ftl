// F7: a feed of 500 items is checked without stalling. Checking runs off
// the main thread in the app (an isolate); these tests keep how long it
// takes in view, with generous limits that catch a slowdown of several
// times, not jitter. Timings are printed for the record.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:cryptography/cryptography.dart' as c;
import 'package:test/test.dart';

/// A 1.0 feed of [n] items, each signed by a test-only key.
Future<String> feed10(int n) async {
  final ed = c.Ed25519();
  final pair = await ed.newKeyPairFromSeed(
    Uint8List.fromList(List.filled(32, 7)),
  );
  final key = base64.encode((await pair.extractPublicKey()).bytes);
  final items = <Map<String, Object?>>[];
  for (var i = 0; i < n; i++) {
    final item = <String, Object?>{
      'id': 'https://perf.example/p/$i',
      'url': 'https://perf.example/p/$i',
      'title': 'Item $i',
      'content_text': 'Body of item $i. ' * 20,
      'date_published': DateTime.utc(
        2026,
        1,
        1,
      ).add(Duration(hours: i)).toIso8601String(),
    };
    final sig = await ed.sign(
      canonicalJsonBytes(itemSigningData10(item)),
      keyPair: pair,
    );
    items.add({...item, 'signature': 'ed25519:${base64.encode(sig.bytes)}'});
  }
  return jsonEncode({
    'version': 'https://ansybl.org/version/1.0',
    'title': 'Performance',
    'author': {'name': 'Perf', 'public_key': 'ed25519:$key'},
    'items': items,
  });
}

void main() {
  test('a 1.0 feed of 500 items is read and checked in seconds', () async {
    final text = await feed10(500);
    final watch = Stopwatch()..start();
    final read = readFeedDocument(text) as FeedRead;
    final checks = await checkFeed10(read.feed);
    watch.stop();
    expect(checks, hasLength(500));
    expect(checks.every((c) => c.status == SignatureStatus.valid), isTrue);
    print('1.0, 500 items: ${watch.elapsedMilliseconds} ms');
    expect(watch.elapsed, lessThan(const Duration(seconds: 30)));
  });

  test('a 1.1 feed of 1,200 entries is checked whole in seconds', () async {
    const root =
        '../../demo/1.1/feeds/dc9af616203f4d3505ab4f518b2ae7b9ce2a6b6be92c0e6d5396705d8bb3468b';
    final watch = Stopwatch()..start();
    final check = await checkFeedRoot11(
      (path) async {
        final f = File('$root/$path');
        return f.existsSync() ? f.readAsBytesSync() : null;
      },
      feedRoot: Uri.parse(
        'https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1/feeds/dc9af616203f4d3505ab4f518b2ae7b9ce2a6b6be92c0e6d5396705d8bb3468b',
      ),
    );
    watch.stop();
    expect(check.problems, isEmpty);
    expect(check.feeds['posts']!.entries.length, greaterThan(1200));
    print(
      '1.1, ${check.feeds['posts']!.entries.length} entries: '
      '${watch.elapsedMilliseconds} ms',
    );
    expect(watch.elapsed, lessThan(const Duration(seconds: 60)));
  });
}
