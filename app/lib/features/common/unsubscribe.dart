import 'package:material_ui/material_ui.dart';

/// Asks before unsubscribing from a feed list (D42); starred items are kept
/// (D14).
Future<bool> confirmUnsubscribe(BuildContext context, String title) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Unsubscribe from $title?'),
        content: const Text(
          "Feeds you follow through it are unfollowed. Items you've starred "
          'are kept, and so are feeds you follow yourself.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Unsubscribe'),
          ),
        ],
      ),
    ) ??
    false;
