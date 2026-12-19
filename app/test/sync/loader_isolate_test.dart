// 1.1 reads in a real background isolate, as the app runs them: the other
// tests read on their own isolate, which hid that a task capturing the
// loader (and its HTTP client) can't be sent to one (fixed in 0.11.1).

import 'dart:io';
import 'dart:isolate';

import 'package:ansybl/ansybl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/sync/loader.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const base = 'https://raw.githubusercontent.com/Nixon-Joseph/ftl/main/demo/1.1';
const many =
    '$base/feeds/dc9af616203f4d3505ab4f518b2ae7b9ce2a6b6be92c0e6d5396705d8bb3468b';
const moved =
    '$base/old-host/feeds/d5a6ea240dbe60e678ee0925edc537ee17f0b7b3ae0deef02048ef26b3d5ee79';

/// Serves the demo feeds at their real addresses.
Future<http.Response> serveDemo(http.Request request) async {
  final path = '${request.url}'.replaceFirst('$base/', '');
  final file = File('../demo/1.1/$path');
  return file.existsSync()
      ? http.Response.bytes(file.readAsBytesSync(), 200)
      : http.Response('', 404);
}

/// As [runInIsolate11], but the isolate's client serves the demo feeds.
Future<T> runDemoInIsolate<T>(Future<T> Function(FeedReader11) task) =>
    Isolate.run<T>(
      () => task(
        FeedReader11(
          FeedClient(client: MockClient(serveDemo), userAgent: 'test'),
        ),
      ),
    );

void main() {
  late ReceivePort port;
  late FeedClient unsendable;

  setUp(() {
    // Like the app's client with open connections, this one can't be sent.
    port = ReceivePort();
    final held = port;
    unsendable = FeedClient(
      client: MockClient((request) {
        held.sendPort;
        return serveDemo(request);
      }),
      userAgent: 'test',
    );
  });
  tearDown(() => port.close());

  test('load, poll, Load older, a move and a list all cross over', () async {
    final loader = FeedLoader(unsendable, run11: runDemoInIsolate);

    final outcome = await loader.load(Uri.parse('$many/feed.ansybl'));
    final read = (outcome as Loaded11).read;
    expect(read.problems, isEmpty);
    expect(read.entries, isNotEmpty);

    expect(await loader.poll11(read.state), isNot(isA<SyncFailed>()));
    expect(await loader.loadOlder11(read.state, 0), isA<SyncChecked>());

    final old = await loader.follow11(Uri.parse(moved)) as SyncChecked;
    final move = await loader.checkMove11(old.state);
    expect(move!.decision.follow, isTrue);

    final list = await loader.readList11(
      Uri.parse('$many/lists/follows.ansybl'),
    );
    expect(list.check.problems, isEmpty);
  });

  test("the app's own runner starts, and reports a failed fetch", () async {
    final loader = FeedLoader(unsendable);
    // Refused at once, with no network: nothing listens on port 1.
    final read = await loader.follow11(Uri.parse('https://127.0.0.1:1/feeds'));
    expect(read, isA<SyncFailed>());
  });
}
