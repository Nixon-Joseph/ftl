import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../router.dart';

/// The list of followed feeds (F2). For now only its empty state: adding
/// feeds arrives in Phase 2.
class FeedsScreen extends StatelessWidget {
  const FeedsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FTL'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About',
            onPressed: () => context.go(Routes.about),
          ),
        ],
      ),
      body: const _EmptyFeeds(),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add feed',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Adding feeds isn't ready yet in this version"),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EmptyFeeds extends StatelessWidget {
  const _EmptyFeeds();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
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
      ),
    );
  }
}
