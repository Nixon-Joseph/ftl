import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../../router.dart';
import '../common/item_list.dart';
import '../common/load_older.dart';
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
          MarkAllReadButton(feedIds: [feedId]),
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
                  : LoadOlder(feedIds: [feedId]),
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
