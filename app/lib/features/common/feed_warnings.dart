import 'package:material_ui/material_ui.dart';

import '../../data/feed_store.dart';
import '../../trust/integrity.dart';
import '../add/messages.dart';
import 'version_messages.dart';

/// What a feed warning means, in plain words (F2, F11).
String warningText(FeedListEntry entry, FeedWarning w) => switch (w) {
  FeedWarning.failedChecks =>
    "${entry.failedChecks} ${entry.failedChecks == 1 ? "item doesn't" : "items don't"} "
        'pass the signature check',
  FeedWarning.keyChanged =>
    "This feed's key has changed. Its new items are labelled as "
        "signed by a key FTL doesn't recognise until you trust "
        'the new key.',
  FeedWarning.history => historyWarning(entry.problems),
  FeedWarning.rotated =>
    "This feed's identity key changed. Its old and new key bundles both "
        'confirm it, so FTL follows the new key: its items are checked '
        'against it from now on.',
  FeedWarning.moveRefused =>
    'This feed says it moved to ${entry.notice?['to']}, but FTL won\'t '
        'follow: ${entry.notice?['reason'] ?? 'it may not be the same publisher'}. '
        'FTL keeps reading it at its old address.',
  FeedWarning.unsupported => noSupportMessage(entry.feed.versionText),
  FeedWarning.failing =>
    "Hasn't refreshed for over a day: "
        '${entry.feed.lastErrorMessage ?? storedErrorSummary(entry.feed.lastError!)}',
};

/// Asks before unfollowing; starred items are kept (D14).
Future<bool> confirmUnfollow(BuildContext context, String title) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Unfollow $title?'),
        content: const Text(
          "Its items will be deleted from this phone. Items you've starred "
          'are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Unfollow'),
          ),
        ],
      ),
    ) ??
    false;
