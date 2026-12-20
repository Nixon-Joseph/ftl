import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart' show FeedClient;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/images/image_store.dart';
import 'package:ftl/main.dart';
import 'package:ftl/providers.dart';
import 'package:ftl/sync/loader.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'feed_host11.dart';

String fixture(String name) =>
    File('../packages/ansybl/test/fixtures/1.0/$name').readAsStringSync();

const feedUrl = 'https://fixtures.example/feed.ansybl';

/// A 1×1 PNG.
final png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

/// A fake web: address to document. Anything else is a 404.
class FakeWeb {
  final pages = <String, String>{};
  final images = <String, Uint8List>{};
  final requested = <Uri>[];

  /// No connection: every request fails to connect (F10).
  bool offline = false;

  /// A 1.1 test feed served as the feed root `exampleRoot`: its folder.
  String? root11;

  late final client = MockClient((request) async {
    requested.add(request.url);
    if (offline) throw http.ClientException('Failed host lookup');
    if (root11 case final dir?) {
      if (serve11(dir, request) case final response?) return response;
    }
    if (serveDemo(request) case final response?) return response;
    if (images[request.url.toString()] case final bytes?) {
      return http.Response.bytes(bytes, 200);
    }
    final page = pages[request.url.toString()];
    return page == null
        ? http.Response('', 404)
        : http.Response.bytes(utf8.encode(page), 200);
  });
}

class Harness {
  Harness(this.tester);

  final WidgetTester tester;
  final db = AppDatabase(NativeDatabase.memory());
  final web = FakeWeb();
  final shares = StreamController<String>.broadcast();
  final opened = <Uri>[];
  final sharedOut = <(String, String?)>[];
  final imagesDir = Directory.systemTemp.createTempSync('ftl_widget_');

  /// Entries a first fetch of a 1.1 feed reads (FeedLoader.history11).
  int history11 = 100;

  Future<void> pump() async {
    addTearDown(() => imagesDir.delete(recursive: true));
    addTearDown(db.close);
    addTearDown(shares.close);
    // Runs first (tear-downs run last-in, first-out), also after a failed
    // expectation: without it, Drift's live queries keep the test running.
    addTearDown(finish);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          packageInfoProvider.overrideWith(
            (ref) async => PackageInfo(
              appName: 'FTL',
              packageName: 'com.devpirates.ftl',
              version: '0.0.1',
              buildNumber: '1',
            ),
          ),
          httpClientProvider.overrideWithValue(web.client),
          // Widget tests run on fake time, where isolates never finish.
          feedLoaderProvider.overrideWith(
            (ref) => FeedLoader(
              FeedClient(client: web.client, userAgent: 'test'),
              readAndCheck: readAndCheck,
              run11: runHere11(
                FeedClient(client: web.client, userAgent: 'test'),
              ),
              history11: history11,
            ),
          ),
          sharedTextProvider.overrideWithValue(shares.stream),
          imageStoreProvider.overrideWithValue(
            ImageStore(
              directory: () async => Directory('${imagesDir.path}/images'),
              client: web.client,
              userAgent: 'test',
            ),
          ),
          sharerProvider.overrideWithValue(
            (text, subject) async => sharedOut.add((text, subject)),
          ),
          linkOpenerProvider.overrideWithValue((uri) async {
            opened.add(uri);
            return true;
          }),
        ],
        child: const FtlApp(),
      ),
    );
    await settle();
  }

  /// Pumps until the app is idle. Each round also lets a little real time
  /// pass: file and image work only finishes in real time, one step (file
  /// check, read, write, request) per round.
  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pumpAndSettle(
        const Duration(milliseconds: 100),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 10),
      );
    }
  }

  /// Unmounts the app so Drift's stream queries stop before the test ends.
  Future<void> finish() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> addViaScreen(String address) async {
    await tester.tap(find.byTooltip('Add feed'));
    await settle();
    await tester.enterText(find.byType(TextField), address);
    await tester.tap(find.text('Preview'));
    await settle();
  }
}

/// A home tab; only the selected one shows its label.
Finder tab(String label) => find.byWidgetPredicate(
  (w) => w is NavigationDestination && w.label == label,
);
