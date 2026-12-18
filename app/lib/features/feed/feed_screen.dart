import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../../sync/refresher.dart';
import '../add/messages.dart';
import '../common/item_list.dart';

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
      if (feed == null || !feed.followed) return;
      final refresher = await ref.read(refresherProvider.future);
      // A pull refreshes now, unless the feed is backing off (F3).
      if (!refresher.isDue(feed, RefreshTrigger.pull)) return;
      final result = await refresher.refresh(feed);
      if (!context.mounted) return;
      if (result == RefreshResult.offline) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                "Couldn't connect. If you're offline, everything already "
                'fetched can still be read.',
              ),
            ),
          );
        return;
      }
      if (result != RefreshResult.failed) return;
      final current = await ref.read(feedProvider(feedId).future);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              "Couldn't refresh: "
              '${current?.lastErrorMessage ?? storedErrorSummary(current?.lastError ?? '')}',
            ),
          ),
        );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          MarkAllReadButton(feedId: feedId),
          const UnreadOnlyButton(),
        ],
      ),
      body: ItemList(
        items: items,
        onRefresh: refresh,
        empty: unreadOnly ? 'No unread items' : 'This feed has no items yet',
      ),
    );
  }
}
