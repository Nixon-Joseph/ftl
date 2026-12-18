// The 1.1 demo feeds in demo/1.1 (made by tool/make_demo_1_1.mjs), served
// from their real addresses: each must check out, and its move, rotation
// or list must do what the demo promises, so a phone shows every 1.1
// feature (FTL's Phase 7).

import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

const base = 'https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1';
const dir = '../../demo/1.1';

/// Serves demo/1.1 at [base], as GitHub does.
final reader = FeedReader11(
  FeedClient(
    client: MockClient((request) async {
      final url = '${request.url}';
      if (!url.startsWith('$base/')) return http.Response('', 404);
      final file = File('$dir/${url.substring(base.length + 1)}');
      return file.existsSync()
          ? http.Response.bytes(file.readAsBytesSync(), 200)
          : http.Response('', 404);
    }),
    userAgent: 'test',
  ),
);

void main() {
  final addresses = (jsonDecode(
    File('$dir/addresses.json').readAsStringSync(),
  ) as Map).cast<String, String>();
  Future<SyncChecked> follow(String name) async =>
      await reader.follow(Uri.parse(addresses[name]!)) as SyncChecked;

  test('every demo feed root checks out where it is served', () async {
    final roots = [
      for (final top in ['feeds', 'old-host/feeds'])
        for (final d in Directory(
          '$dir/$top',
        ).listSync().whereType<Directory>())
          '$top/${d.uri.pathSegments.where((s) => s.isNotEmpty).last}',
    ];
    expect(roots, hasLength(7));
    for (final root in roots) {
      final read = await reader.follow(Uri.parse('$base/$root'));
      expect(read, isA<SyncChecked>(), reason: root);
      expect((read as SyncChecked).problems, isEmpty, reason: root);
    }
  });

  test('many posts: more than a first fetch reads, for Load older', () async {
    final read = await follow('many');
    expect(read.state.posts.seq, greaterThan(2));
    expect(read.state.posts.totalCount, greaterThan(1000));
    final older = await reader.loadOlder(read.state, 0);
    expect((older as SyncChecked).problems, isEmpty);
    expect(older.entries, isNotEmpty);
    expect(withdrawnGuids(read.entries), hasLength(1));
  });

  test('moved: followed to the same identity', () async {
    final moved = await reader.checkMove((await follow('moved')).state);
    expect(moved!.decision.kind, MoveKind.move);
    expect(moved.decision.follow, isTrue);
    expect(moved.target!.problems, isEmpty);
  });

  test('rotated: followed, both bundles confirming', () async {
    final moved = await reader.checkMove((await follow('rotated')).state);
    expect(moved!.decision.kind, MoveKind.rotation);
    expect(moved.decision.follow, isTrue);
  });

  test('stranger: refused', () async {
    final moved = await reader.checkMove((await follow('stranger')).state);
    expect(moved!.decision.follow, isFalse);
  });

  test('the unlisted list and "who they follow" check out', () async {
    final unlisted = await reader.readList(Uri.parse(addresses['list']!));
    expect(unlisted.check.problems, isEmpty);
    expect(unlisted.check.unlisted, isTrue);
    expect(unlisted.check.sources, hasLength(4));
    for (final source in unlisted.check.sources) {
      final read = await reader.follow(Uri.parse(source.feedRoot));
      expect(
        (read as SyncChecked).state.fingerprint,
        source.fingerprint,
        reason: source.feedRoot,
      );
    }
    final follows = await reader.readList(
      Uri.parse('${addresses['many']}/lists/follows.ansybl'),
    );
    expect(follows.check.problems, isEmpty);
    expect(follows.check.sources, hasLength(2));
  });
}
