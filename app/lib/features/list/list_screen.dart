import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/item_store.dart';
import '../../providers.dart';
import '../../router.dart';
import '../common/item_list.dart';
import '../common/load_older.dart';
import '../common/refresh_message.dart';

/// A subscribed list as one feed (D43): the items of every feed it names,
/// mixed together, newest first unless the person chose otherwise.
class ListScreen extends ConsumerWidget {
  const ListScreen({super.key, required this.listId});

  final int listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(subscribedListProvider(listId));
    final items = ref.watch(listItemsProvider(listId));
    final unreadOnly = ref.watch(unreadOnlyProvider).value ?? false;
    final sort = ref.watch(itemSortProvider).value ?? ItemSort.newest;
    final feedIds = list?.feedIds ?? const <int>[];
    final older = [
      for (final id in feedIds)
        if (ref.watch(olderChunkProvider(id)).value != null) id,
    ];
    final loadOlder = older.isEmpty ? null : LoadOlder(feedIds: older);

    Future<void> refresh() async {
      final refresher = await ref.read(refresherProvider.future);
      final results = await refresher.refreshList(listId);
      final message = refreshMessage(results.values);
      if (message == null || !context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          list?.displayTitle ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          MarkAllReadButton(feedIds: feedIds),
          const UnreadOnlyButton(),
          MenuAnchor(
            builder: (_, menu, _) => IconButton(
              icon: const Icon(Icons.more_vert),
              tooltip: 'More',
              onPressed: () => menu.isOpen ? menu.close() : menu.open(),
            ),
            menuChildren: [
              for (final (value, text) in const [
                (ItemSort.newest, 'Newest first'),
                (ItemSort.oldest, 'Oldest first'),
              ])
                RadioMenuButton<ItemSort>(
                  value: value,
                  groupValue: sort,
                  onChanged: (_) =>
                      ref.read(itemStoreProvider).setItemSort(value),
                  child: Text(text),
                ),
              const Divider(height: 1),
              MenuItemButton(
                leadingIcon: const Icon(Icons.info_outline),
                onPressed: () => context.push(Routes.listDetails(listId)),
                child: const Text('List details'),
              ),
            ],
          ),
        ],
      ),
      body: ItemList(
        items: items,
        onRefresh: refresh,
        showFeed: true,
        // Older items belong at the old end of the list.
        header: sort == ItemSort.oldest ? loadOlder : null,
        footer: sort == ItemSort.newest ? loadOlder : null,
        empty: unreadOnly
            ? 'No unread items'
            : 'The feeds on this list have no items yet',
      ),
    );
  }
}
