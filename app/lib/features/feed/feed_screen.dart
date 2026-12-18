import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../../router.dart';
import '../common/item_list.dart';
import '../common/refresh_feed.dart';
import '../common/version_messages.dart';

/// One feed's items, newest first (F8).
class FeedScreen extends ConsumerWidget {
  const FeedScreen({super.key, required this.feedId});

  final int feedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feed = ref.watch(feedProvider(feedId)).value;
    final unreadOnly = ref.watch(unreadOnlyProvider).value ?? false;
    final items = ref.watch(feedItemsProvider(feedId));
    final title = switch (feed) {
      null => '',
      _ when feed.title.trim().isNotEmpty => feed.title.trim(),
      _ => Uri.parse(feed.url).host,
    };

    Future<void> refresh() async {
      if (feed != null) await refreshOneFeed(context, ref, feed, pull: true);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          MarkAllReadButton(feedId: feedId),
          const UnreadOnlyButton(),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Feed details',
            onPressed: () => context.push(Routes.feedDetails(feedId)),
          ),
        ],
      ),
      body: Column(
        children: [
          // A feed of a version FTL doesn't fully know says so (F6, D9).
          if (feed?.support case 'partial' || 'none')
            _VersionBanner(
              feed!.support == 'none'
                  ? noSupportMessage(feed.versionText)
                  : partialSupportMessage(feed.versionText),
            ),
          Expanded(
            child: ItemList(
              items: items,
              onRefresh: refresh,
              footer: ref.watch(olderChunkProvider(feedId)).value == null
                  ? null
                  : _LoadOlder(feedId: feedId),
              empty: unreadOnly
                  ? 'No unread items'
                  : 'This feed has no items yet',
            ),
          ),
        ],
      ),
    );
  }
}

/// **Load older** at the end of a 1.1 feed (F5): the chunk before the
/// oldest held, checked against the feed's signed index first.
class _LoadOlder extends ConsumerStatefulWidget {
  const _LoadOlder({required this.feedId});

  final int feedId;

  @override
  ConsumerState<_LoadOlder> createState() => _LoadOlderState();
}

class _LoadOlderState extends ConsumerState<_LoadOlder> {
  bool _loading = false;

  Future<void> _load() async {
    setState(() => _loading = true);
    final refresher = await ref.read(refresherProvider.future);
    final result = await refresher.loadOlder(widget.feedId);
    if (!mounted) return;
    setState(() => _loading = false);
    final message =
        result.problem ??
        switch (result.added) {
          0 => 'No older items to show',
          1 => '1 older item',
          final n => '$n older items',
        };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Center(
      child: _loading
          ? const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : OutlinedButton(onPressed: _load, child: const Text('Load older')),
    ),
  );
}

class _VersionBanner extends StatelessWidget {
  const _VersionBanner(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: scheme.onSecondaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
