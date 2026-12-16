import 'package:ansybl/ansybl.dart' show FeedClient;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'data/database.dart';
import 'data/feed_store.dart';
import 'data/feed_writer.dart';
import 'router.dart';
import 'share.dart';
import 'sync/loader.dart';
import 'sync/refresher.dart';

/// The app's single database. Tests override it with an in-memory one.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase.open();
  ref.onDispose(db.close);
  return db;
});

final routerProvider = Provider<GoRouter>((ref) {
  final router = createRouter();
  ref.onDispose(router.dispose);
  return router;
});

/// The installed app's name and version, for About (F13).
final packageInfoProvider = FutureProvider<PackageInfo>(
  (ref) => PackageInfo.fromPlatform(),
);

/// The running FTL version, e.g. `0.1.0`.
final appVersionProvider = FutureProvider<String>(
  (ref) async => (await ref.watch(packageInfoProvider.future)).version,
);

/// The time now. Tests override it.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// The HTTP client every fetch goes through. Tests override it.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final feedLoaderProvider = Provider<FeedLoader>(
  (ref) => FeedLoader(
    FeedClient(
      client: ref.watch(httpClientProvider),
      userAgent: 'FTL (+https://github.com/Nixon-Joseph/ftl)',
    ),
  ),
);

final feedWriterProvider = Provider<FeedWriter>(
  (ref) =>
      FeedWriter(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

final feedStoreProvider = Provider<FeedStore>(
  (ref) => FeedStore(ref.watch(databaseProvider)),
);

final refresherProvider = FutureProvider<Refresher>(
  (ref) async => Refresher(
    db: ref.watch(databaseProvider),
    loader: ref.watch(feedLoaderProvider),
    appVersion: await ref.watch(appVersionProvider.future),
    clock: ref.watch(clockProvider),
  ),
);

final feedSortProvider = StreamProvider<FeedSort>(
  (ref) => ref.watch(feedStoreProvider).watchSort(),
);

/// The followed feeds, in the chosen order (F2).
final feedListProvider = StreamProvider<List<FeedListEntry>>((ref) async* {
  final sort = await ref.watch(feedSortProvider.future);
  yield* ref.watch(feedStoreProvider).watchFeedList(sort);
});

/// Text shared to FTL from other apps (F1). Tests override it.
final sharedTextProvider = Provider<Stream<String>>((ref) => sharedTexts());
