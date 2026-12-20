import 'dart:io' show Directory;

import 'package:drift/drift.dart' show OrderingTerm;
import 'package:ansybl/ansybl.dart' show FeedClient;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/database.dart';
import 'data/feed_store.dart';
import 'data/feed_writer.dart';
import 'data/item_store.dart';
import 'data/settings_store.dart';
import 'data/subscribed_list.dart';
import 'images/image_store.dart';
import 'router.dart';
import 'share.dart';
import 'sync/list_follower.dart';
import 'sync/loader.dart';
import 'sync/refresher.dart';
import 'trust/labels.dart';
import 'trust/trusted_keys.dart';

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

/// How FTL names itself to servers, for feeds and images alike.
const userAgent = 'FTL (+https://github.com/Nixon-Joseph/ftl)';

final feedLoaderProvider = Provider<FeedLoader>(
  (ref) => FeedLoader(
    FeedClient(client: ref.watch(httpClientProvider), userAgent: userAgent),
    clock: ref.watch(clockProvider),
  ),
);

final listFollowerProvider = Provider<ListFollower>(
  (ref) => ListFollower(
    db: ref.watch(databaseProvider),
    loader: ref.watch(feedLoaderProvider),
    clock: ref.watch(clockProvider),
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
    lists: ref.watch(listFollowerProvider),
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

/// Every subscribed feed list (D42).
final feedListsProvider = StreamProvider<List<FeedList>>(
  (ref) => ref.watch(feedStoreProvider).watchLists(),
);

/// The home screen's rows: subscribed lists, each as one feed, and the
/// feeds not followed only through one (F2, D43).
final homeEntriesProvider = Provider<AsyncValue<List<HomeEntry>>>((ref) {
  final feeds = ref.watch(feedListProvider);
  final lists = ref.watch(feedListsProvider);
  final sort = ref.watch(feedSortProvider).value ?? FeedSort.newest;
  return switch ((feeds, lists)) {
    (AsyncValue(:final error?, :final stackTrace), _) ||
    (
      _,
      AsyncValue(:final error?, :final stackTrace),
    ) => AsyncError(error, stackTrace ?? StackTrace.empty),
    (AsyncValue(value: final feeds?), AsyncValue(value: final lists?)) =>
      AsyncData(homeEntries(feeds, lists, sort)),
    _ => const AsyncLoading(),
  };
});

/// One subscribed list and its feeds (D43); null while loading, and once
/// it's gone.
final subscribedListProvider = Provider.family<SubscribedList?, int>((
  ref,
  listId,
) {
  final feeds = ref.watch(feedListProvider).value;
  final list = ref
      .watch(feedListsProvider)
      .value
      ?.where((l) => l.id == listId)
      .firstOrNull;
  return feeds == null || list == null ? null : SubscribedList(list, feeds);
});

/// How subscribed lists sort their items (D43).
final itemSortProvider = StreamProvider<ItemSort>(
  (ref) => ref.watch(itemStoreProvider).watchItemSort(),
);

/// The items of every feed on a subscribed list, mixed together (D43).
final listItemsProvider = StreamProvider.family<List<ItemEntry>, int>((
  ref,
  listId,
) async* {
  // Only which feeds it has: reading an item mustn't start the list afresh.
  final ids = ref.watch(
    subscribedListProvider(listId).select((l) => l?.feedIds.join(',')),
  );
  final unreadOnly = await ref.watch(unreadOnlyProvider.future);
  final sort = await ref.watch(itemSortProvider.future);
  if (ids == null) return;
  yield* ref
      .watch(itemStoreProvider)
      .watchItems(
        feedIds: [
          for (final id in ids.split(','))
            if (id.isNotEmpty) int.parse(id),
        ],
        unreadOnly: unreadOnly,
        sort: sort,
      );
});

/// Text shared to FTL from other apps (F1). Tests override it.
final sharedTextProvider = Provider<Stream<String>>((ref) => sharedTexts());

final itemStoreProvider = Provider<ItemStore>(
  (ref) => ItemStore(ref.watch(databaseProvider)),
);

/// Whether item lists show unread items only (F8).
final unreadOnlyProvider = StreamProvider<bool>(
  (ref) => ref.watch(itemStoreProvider).watchUnreadOnly(),
);

/// One feed, by id.
/// The chunk **Load older** reads next for a 1.1 feed; null when there's
/// none (F5).
final olderChunkProvider = StreamProvider.family<int?, int>(
  (ref, feedId) => ref.watch(itemStoreProvider).watchOlderChunk(feedId),
);

/// A 1.1 feed's state from its last refresh; null for a 1.0 feed.
final syncStateProvider = StreamProvider.family<SyncState?, int>(
  (ref, feedId) => ref.watch(feedStoreProvider).watchSyncState(feedId),
);

/// A subscribed feed list (D42); null once it's gone.
final feedListByIdProvider = StreamProvider.family<FeedList?, int>(
  (ref, id) => ref.watch(feedStoreProvider).watchList(id),
);

final feedProvider = StreamProvider.family<Feed?, int>(
  (ref, feedId) => ref.watch(itemStoreProvider).watchFeed(feedId),
);

/// One feed's items, newest first, with the unread filter applied (F8).
final feedItemsProvider = StreamProvider.family<List<ItemEntry>, int>((
  ref,
  feedId,
) async* {
  final unreadOnly = await ref.watch(unreadOnlyProvider.future);
  yield* ref
      .watch(itemStoreProvider)
      .watchItems(feedIds: [feedId], unreadOnly: unreadOnly);
});

/// Every followed feed's items, newest first: the **All** timeline (D13).
final allItemsProvider = StreamProvider<List<ItemEntry>>((ref) async* {
  final unreadOnly = await ref.watch(unreadOnlyProvider.future);
  yield* ref.watch(itemStoreProvider).watchItems(unreadOnly: unreadOnly);
});

/// One item with its feed, by the item's row id (F8).
final itemProvider = StreamProvider.family<ItemEntry?, int>(
  (ref, id) => ref.watch(itemStoreProvider).watchItem(id),
);

/// Opens a web address outside FTL. Tests override it.
final linkOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => SettingsStore(ref.watch(databaseProvider)),
);

/// When remote images load (D19).
final loadImagesProvider = StreamProvider<LoadImages>(
  (ref) => ref.watch(settingsStoreProvider).watchLoadImages(),
);

/// The one image loader and its 200 MB cache (D19, F10, D39). Tests
/// override it with one in a temporary folder.
final imageStoreProvider = Provider<ImageStore>(
  (ref) => ImageStore(
    directory: () async =>
        Directory('${(await getApplicationCacheDirectory()).path}/images'),
    client: ref.watch(httpClientProvider),
    userAgent: userAgent,
  ),
);

/// Whether an image is already on the phone.
final imageCachedProvider = FutureProvider.family<bool, Uri>(
  (ref, url) => ref.watch(imageStoreProvider).isCached(url),
);

/// Every starred item, newest first, of followed feeds or not (F9, D14).
final starredItemsProvider = StreamProvider<List<ItemEntry>>(
  (ref) => ref.watch(itemStoreProvider).watchItems(starredOnly: true),
);

/// Starred items their publisher has removed since, for the note in
/// Starred (F5).
final removedStarredProvider = StreamProvider<int>(
  (ref) => ref.watch(itemStoreProvider).watchRemovedStarred(),
);

/// Sends text through Android's share sheet. Tests override it.
final sharerProvider =
    Provider<Future<void> Function(String text, String? subject)>(
      (ref) => (text, subject) async {
        await SharePlus.instance.share(
          ShareParams(text: text, subject: subject),
        );
      },
    );

/// The keys FTL trusts, for item labels (F7, D12).
final trustedKeysProvider = StreamProvider<TrustedKeys>(
  (ref) => watchTrustedKeys(ref.watch(databaseProvider)),
);

/// One item's label, recomputed when feeds are followed or unfollowed;
/// null until the trusted keys are read, so no wrong label flashes.
ItemLabel? labelOf(WidgetRef ref, ItemEntry entry) => ref
    .watch(trustedKeysProvider)
    .value
    ?.labelOf(entry.item, partialSupport: entry.feed.support == 'partial');

/// Every stored item of one feed, unfiltered: for feed details (F11).
final feedAllItemsProvider = StreamProvider.family<List<ItemEntry>, int>(
  (ref, feedId) => ref.watch(itemStoreProvider).watchItems(feedIds: [feedId]),
);

/// Every key seen for one feed, newest first (F11, D16).
final feedKeysProvider = StreamProvider.family<List<FeedKey>, int>((
  ref,
  feedId,
) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.feedKeys)
        ..where((k) => k.feedId.equals(feedId))
        ..orderBy([(k) => OrderingTerm.desc(k.lastSeenAt)]))
      .watch();
});
