import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../providers.dart';
import '../../sync/refresher.dart';
import '../add/messages.dart';

/// Refreshes one followed feed and says what went wrong, if anything (F3,
/// F10). A [pull] respects backoff; **Refresh now** in feed details doesn't.
Future<void> refreshOneFeed(
  BuildContext context,
  WidgetRef ref,
  Feed feed, {
  required bool pull,
}) async {
  if (!feed.followed) return;
  final refresher = await ref.read(refresherProvider.future);
  if (pull && !refresher.isDue(feed, RefreshTrigger.pull)) return;
  final result = await refresher.refresh(feed);
  if (!context.mounted) return;
  final String? message;
  switch (result) {
    case RefreshResult.offline:
      message =
          "Couldn't connect. If you're offline, everything already fetched "
          'can still be read.';
    case RefreshResult.failed:
      final current = await ref.read(feedProvider(feed.id).future);
      message =
          "Couldn't refresh: "
          '${current?.lastErrorMessage ?? storedErrorSummary(current?.lastError ?? '')}';
    case RefreshResult.updated ||
        RefreshResult.notModified ||
        RefreshResult.notSupported:
      message = pull ? null : 'Refreshed';
  }
  if (message == null || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
