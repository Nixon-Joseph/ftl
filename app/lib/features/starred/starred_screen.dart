import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../common/item_list.dart';

/// Every starred item, newest first, including those of feeds no longer
/// followed (F9, D14).
///
/// A starred item its publisher removes leaves Starred too, and a note
/// here says so, never calling it deleted (F5, CHUNK §9).
class StarredScreen extends ConsumerWidget {
  const StarredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final removed = ref.watch(removedStarredProvider).value ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Starred')),
      body: Column(
        children: [
          if (removed > 0)
            MaterialBanner(
              leading: const Icon(Icons.info_outline),
              content: Text(
                removed == 1
                    ? 'One starred item was removed by its publisher.'
                    : '$removed starred items were removed by their '
                          'publishers.',
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      ref.read(itemStoreProvider).dismissRemovedStarred(),
                  child: const Text('OK'),
                ),
              ],
            ),
          Expanded(
            child: ItemList(
              items: ref.watch(starredItemsProvider),
              showFeed: true,
              empty:
                  'Items you star show up here, and stay even if you stop '
                  'following their feed.',
            ),
          ),
        ],
      ),
    );
  }
}
