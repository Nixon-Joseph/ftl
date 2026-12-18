import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../common/item_list.dart';

/// Every starred item, newest first, including those of feeds no longer
/// followed (F9, D14).
class StarredScreen extends ConsumerWidget {
  const StarredScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Starred')),
    body: ItemList(
      items: ref.watch(starredItemsProvider),
      showFeed: true,
      empty:
          "Items you star show up here, and stay even if you stop following "
          'their feed.',
    ),
  );
}
