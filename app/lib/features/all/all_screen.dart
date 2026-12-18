import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../../sync/refresher.dart';
import '../common/item_list.dart';

/// Every followed feed's items together, newest first (F8, D13).
class AllScreen extends ConsumerWidget {
  const AllScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadOnly = ref.watch(unreadOnlyProvider).value ?? false;
    final items = ref.watch(allItemsProvider);

    Future<void> refresh() async {
      final refresher = await ref.read(refresherProvider.future);
      final results = await refresher.refreshAll(RefreshTrigger.pull);
      final failed = results.values
          .where((r) => r == RefreshResult.failed)
          .length;
      if (failed == 0 || !context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            failed == results.length
                ? "Couldn't refresh: check your connection. Everything "
                      'stored is still here.'
                : failed == 1
                ? "1 feed couldn't be refreshed"
                : "$failed feeds couldn't be refreshed",
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('All'),
        actions: const [MarkAllReadButton(), UnreadOnlyButton()],
      ),
      body: ItemList(
        items: items,
        onRefresh: refresh,
        showFeed: true,
        empty: unreadOnly
            ? 'No unread items'
            : 'Items from every feed you follow show up here.',
      ),
    );
  }
}
