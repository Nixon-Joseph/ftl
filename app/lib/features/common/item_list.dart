import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/item_store.dart';
import '../../providers.dart';
import '../../router.dart';
import 'feed_icon.dart';
import 'label_views.dart';
import 'item_headline.dart';
import 'time_ago.dart';

/// The **Unread only** switch in a list's app bar; one setting for every
/// list (F8).
class UnreadOnlyButton extends ConsumerWidget {
  const UnreadOnlyButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadOnly = ref.watch(unreadOnlyProvider).value ?? false;
    return IconButton(
      isSelected: unreadOnly,
      icon: const Icon(Icons.filter_list),
      selectedIcon: const Icon(Icons.filter_list_alt),
      tooltip: unreadOnly ? 'Show all items' : 'Show unread only',
      onPressed: () => ref.read(itemStoreProvider).setUnreadOnly(!unreadOnly),
    );
  }
}

/// **Mark all as read**, for [feedIds] (one feed, or a list's) or All (F9),
/// with Undo.
class MarkAllReadButton extends ConsumerWidget {
  const MarkAllReadButton({super.key, this.feedIds});

  final List<int>? feedIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    icon: const Icon(Icons.done_all),
    tooltip: 'Mark all as read',
    onPressed: () async {
      final messenger = ScaffoldMessenger.of(context);
      final store = ref.read(itemStoreProvider);
      final ids = await store.markAllRead(feedIds: feedIds);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(switch (ids.length) {
              0 => 'Nothing unread',
              1 => '1 item marked as read',
              final n => '$n items marked as read',
            }),
            action: ids.isEmpty
                ? null
                : SnackBarAction(
                    label: 'Undo',
                    onPressed: () => store.markUnread(ids),
                  ),
          ),
        );
    },
  );
}

/// A list of items, newest first, with pull to refresh (F8). With
/// [showFeed], each item shows its feed's icon and title (the **All**
/// timeline).
class ItemList extends ConsumerWidget {
  const ItemList({
    super.key,
    required this.items,
    this.onRefresh,
    required this.empty,
    this.showFeed = false,
    this.header,
    this.footer,
  });

  final AsyncValue<List<ItemEntry>> items;

  /// Shown before the first item.
  final Widget? header;

  /// Shown after the last item, such as **Load older** (F5).
  final Widget? footer;

  /// Pull to refresh; none for lists that don't fetch (Starred).
  final Future<void> Function()? onRefresh;

  /// Shown when there are no items, or no unread ones with the filter on.
  final String empty;
  final bool showFeed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final before = header == null ? 0 : 1;
    final Widget list = switch (items) {
      AsyncData(value: final list) when list.isEmpty => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ?header,
          ?footer,
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 64, 32, 32),
            child: Text(
              empty,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
      AsyncData(value: final list) => ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: before + list.length + (footer == null ? 0 : 1),
        itemBuilder: (_, i) => i < before
            ? header!
            : i == before + list.length
            ? footer!
            : ItemTile(entry: list[i - before], showFeed: showFeed),
      ),
      AsyncError(:final error) => ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(32),
            child: Text("Couldn't open the items: $error"),
          ),
        ],
      ),
      _ => const SizedBox.shrink(),
    };
    final refresh = onRefresh;
    return refresh == null
        ? list
        : RefreshIndicator(onRefresh: refresh, child: list);
  }
}

/// One item in a list: title (or the start of its text), date, read or
/// unread, starred (F8).
class ItemTile extends ConsumerWidget {
  const ItemTile({super.key, required this.entry, this.showFeed = false});

  final ItemEntry entry;
  final bool showFeed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final item = entry.item;
    final unread = !item.read;
    final when = timeAgo(context, entry.date, now);
    final label = labelOf(ref, entry);

    return MergeSemantics(
      child: ListTile(
        leading: showFeed
            ? FeedIcon(
                title: entry.feedTitle,
                iconUrl: entry.feed.iconUrl,
                size: 32,
              )
            : null,
        title: Text(
          itemHeadline(item),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: unread ? const TextStyle(fontWeight: FontWeight.w600) : null,
        ),
        subtitle: Row(
          children: [
            if (label != null) ...[LabelMark(label), const SizedBox(width: 4)],
            Flexible(
              child: Text(
                showFeed ? '${entry.feedTitle} · $when' : when,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.starred)
              Icon(
                Icons.star,
                size: 20,
                color: theme.colorScheme.tertiary,
                semanticLabel: 'Starred',
              ),
            if (unread)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Semantics(
                  label: 'Unread',
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
          ],
        ),
        onTap: () => context.push(Routes.item(item.id)),
      ),
    );
  }
}
