import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/feed_store.dart';
import '../../data/subscribed_list.dart';
import '../../providers.dart';
import '../../router.dart';
import '../../sync/refresher.dart';
import '../common/refresh_message.dart';
import '../add/messages.dart';
import '../common/feed_icon.dart';
import '../common/time_ago.dart';
import '../common/version_messages.dart';
import '../common/feed_warnings.dart';
import '../common/unsubscribe.dart';

/// The list of followed feeds, and the home screen (F2). A subscribed list
/// is one row among them (D43).
class FeedsScreen extends ConsumerStatefulWidget {
  const FeedsScreen({super.key});

  @override
  ConsumerState<FeedsScreen> createState() => _FeedsScreenState();
}

class _FeedsScreenState extends ConsumerState<FeedsScreen> {
  @override
  void initState() {
    super.initState();
    // Feeds refresh when the app opens (F3, D24): only those not fetched in
    // the last 15 minutes and not backing off.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final refresher = await ref.read(refresherProvider.future);
      await refresher.refreshAll(RefreshTrigger.appOpen);
    });
  }

  Future<void> _pullToRefresh() async {
    final refresher = await ref.read(refresherProvider.future);
    final results = await refresher.refreshAll(RefreshTrigger.pull);
    if (!mounted) return;
    final message = refreshMessage(results.values);
    if (message != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final feeds = ref.watch(homeEntriesProvider);
    final sort = ref.watch(feedSortProvider).value ?? FeedSort.newest;

    return Scaffold(
      appBar: AppBar(
        title: const Text('FTL'),
        actions: [
          PopupMenuButton<FeedSort>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort',
            initialValue: sort,
            onSelected: (s) => ref.read(feedStoreProvider).setSort(s),
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: FeedSort.newest,
                child: Text('Newest item first'),
              ),
              PopupMenuItem(value: FeedSort.title, child: Text('By title')),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.go(Routes.settings),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () => context.go(Routes.about),
          ),
        ],
      ),
      body: switch (feeds) {
        AsyncData(value: final list) when list.isEmpty => const _EmptyFeeds(),
        AsyncData(value: final list) => RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: list.length,
            itemBuilder: (_, i) => switch (list[i]) {
              final FeedListEntry feed => _FeedTile(entry: feed),
              final SubscribedList list => _ListTile(entry: list),
              _ => const SizedBox.shrink(),
            },
          ),
        ),
        AsyncError(:final error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text("Couldn't open the feed list: $error"),
          ),
        ),
        _ => const SizedBox.shrink(),
      },
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add feed',
        onPressed: () => context.go(Routes.add),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _FeedTile extends ConsumerWidget {
  const _FeedTile({required this.entry});
  final FeedListEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final feed = entry.feed;
    final warnings = entry.warnings(now);
    final subtitle = switch (feed) {
      _ when warnings.contains(FeedWarning.history) =>
        "Its history doesn't check out",
      _ when warnings.contains(FeedWarning.moveRefused) =>
        'Says it moved; not followed',
      _ when warnings.contains(FeedWarning.rotated) =>
        'Its identity key changed',
      _ when warnings.contains(FeedWarning.unsupported) =>
        "Uses ${versionName(feed.versionText)}, which FTL can't read yet",
      _ when warnings.contains(FeedWarning.failing) => storedErrorSummary(
        feed.lastError!,
      ),
      _ when feed.lastChangeAt != null =>
        'Changed ${timeAgo(context, feed.lastChangeAt!, now, midSentence: true)}',
      _ => 'Nothing yet',
    };

    return ListTile(
      leading: FeedIcon(title: entry.displayTitle, iconUrl: feed.iconUrl),
      title: Text(
        entry.displayTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: entry.unread > 0
            ? const TextStyle(fontWeight: FontWeight.w600)
            : null,
      ),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (warnings.isNotEmpty)
            IconButton(
              icon: Icon(Icons.warning_amber, color: theme.colorScheme.error),
              tooltip: 'Warnings',
              // The mark opens the feed's details, which explain it (F2, F11).
              onPressed: () => context.push(Routes.feedDetails(feed.id)),
            ),
          if (entry.unread > 0)
            Badge(
              label: Text(
                '${entry.unread}',
                semanticsLabel: '${entry.unread} unread',
              ),
              largeSize: 22,
              padding: const EdgeInsets.symmetric(horizontal: 7),
            ),
        ],
      ),
      onTap: () => context.go(Routes.feed(feed.id)),
      onLongPress: () => _showActions(context, ref, entry),
    );
  }
}

/// A subscribed list, as one feed (D43).
class _ListTile extends ConsumerWidget {
  const _ListTile({required this.entry});
  final SubscribedList entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final now = ref.watch(clockProvider)();
    final id = entry.list.id;
    final n = entry.feeds.length;
    return ListTile(
      leading: ExcludeSemantics(
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.secondaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.dynamic_feed, color: scheme.onSecondaryContainer),
        ),
      ),
      title: Text(
        entry.displayTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: entry.unread > 0
            ? const TextStyle(fontWeight: FontWeight.w600)
            : null,
      ),
      subtitle: Text(
        [
          n == 1 ? '1 feed' : '$n feeds',
          if (entry.lastChangeAt case final at?)
            'changed ${timeAgo(context, at, now, midSentence: true)}',
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (entry.hasWarning(now))
            IconButton(
              icon: Icon(Icons.warning_amber, color: scheme.error),
              tooltip: 'Warnings',
              onPressed: () => context.push(Routes.listDetails(id)),
            ),
          if (entry.unread > 0)
            Badge(
              label: Text(
                '${entry.unread}',
                semanticsLabel: '${entry.unread} unread',
              ),
              largeSize: 22,
              padding: const EdgeInsets.symmetric(horizontal: 7),
            ),
        ],
      ),
      onTap: () => context.go(Routes.list(id)),
      onLongPress: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (sheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(title: Text(entry.displayTitle)),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text('List details'),
                onTap: () {
                  Navigator.of(sheet).pop();
                  context.push(Routes.listDetails(id));
                },
              ),
              ListTile(
                leading: const Icon(Icons.remove_circle_outline),
                title: const Text('Unsubscribe'),
                onTap: () async {
                  Navigator.of(sheet).pop();
                  final lists = ref.read(listFollowerProvider);
                  final ok = await confirmUnsubscribe(
                    context,
                    entry.displayTitle,
                  );
                  if (ok) await lists.unsubscribe(id);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _showActions(
  BuildContext context,
  WidgetRef ref,
  FeedListEntry entry,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (sheet) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          title: Text(entry.displayTitle),
          subtitle: Text(entry.feed.url),
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('Feed details'),
          onTap: () {
            Navigator.of(sheet).pop();
            context.push(Routes.feedDetails(entry.feed.id));
          },
        ),
        ListTile(
          leading: const Icon(Icons.remove_circle_outline),
          title: const Text('Unfollow'),
          onTap: () async {
            Navigator.of(sheet).pop();
            final ok = await confirmUnfollow(context, entry.displayTitle);
            if (ok) await ref.read(feedStoreProvider).unfollow(entry.feed.id);
          },
        ),
      ],
    ),
  ),
);

class _EmptyFeeds extends StatelessWidget {
  const _EmptyFeeds();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Scrolls when large text doesn't fit (F2).
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight),
          child: Center(child: _content(theme)),
        ),
      ),
    );
  }

  Widget _content(ThemeData theme) => Padding(
    padding: const EdgeInsets.all(32),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.rss_feed,
          size: 64,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: 16),
        Text('No feeds yet', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          "Tap + and paste a feed's address, or share a link to FTL "
          'from your browser.',
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
