import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';
import '../../sync/refresher.dart';
import '../common/refresh_message.dart';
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
      final message = refreshMessage(results.values);
      if (message == null || !context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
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
