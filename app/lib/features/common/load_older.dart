import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';

/// **Load older** (F5): for each of [feedIds], the chunk before the oldest
/// held, checked against the feed's signed index first.
class LoadOlder extends ConsumerStatefulWidget {
  const LoadOlder({super.key, required this.feedIds});

  final List<int> feedIds;

  @override
  ConsumerState<LoadOlder> createState() => _LoadOlderState();
}

class _LoadOlderState extends ConsumerState<LoadOlder> {
  bool _loading = false;

  Future<void> _load() async {
    setState(() => _loading = true);
    var added = 0;
    final problems = <String>[];
    try {
      final refresher = await ref.read(refresherProvider.future);
      for (final id in widget.feedIds) {
        try {
          final result = await refresher.loadOlder(id);
          added += result.added;
          if (result.problem case final problem?) problems.add(problem);
        } on Object catch (e) {
          // One feed failing never stops the others.
          problems.add("Couldn't load older items: $e");
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
    if (!mounted) return;
    final count = switch (added) {
      0 => 'No older items to show',
      1 => '1 older item',
      final n => '$n older items',
    };
    final message = switch (problems.length) {
      0 => count,
      _ when widget.feedIds.length == 1 => problems.single,
      1 => "$count. 1 feed couldn't load older ones",
      final n => "$count. $n feeds couldn't load older ones",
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
