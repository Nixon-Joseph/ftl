import 'package:drift/drift.dart';

import '../data/database.dart';
import 'labels.dart';

/// The keys FTL trusts right now (D12): each feed's trusted key, and which
/// of them belong to followed feeds.
final class TrustedKeys {
  const TrustedKeys({
    required this.followed,
    required this.byFeed,
    this.pendingByFeed = const {},
  });

  /// Trusted keys of every followed feed.
  final Set<String> followed;

  /// Each known feed's trusted keys, followed or not.
  final Map<int, Set<String>> byFeed;

  /// Each feed's new keys awaiting **Trust the new key** (D16).
  final Map<int, Set<String>> pendingByFeed;

  /// Whether [item] is signed by its feed's new, not yet trusted key.
  bool signedByPendingKey(Item item) =>
      item.signedBy != null &&
      (pendingByFeed[item.feedId]?.contains(item.signedBy) ?? false);

  /// An item's label: verified when it's signed by its own feed's key or
  /// by the key of any followed feed (D12).
  ItemLabel labelOf(Item item, {bool partialSupport = false}) => labelFor(
    status: item.signatureStatus,
    signedBy: item.signedBy,
    trustedKeys: {...followed, ...?byFeed[item.feedId]},
    partialSupport: partialSupport,
  );
}

/// Every trusted and pending key, kept up to date: following, unfollowing and
/// **Trust the new key** change the labels at once (F7).
Stream<TrustedKeys> watchTrustedKeys(AppDatabase db) {
  final query = db.select(db.feedKeys).join([
    innerJoin(db.feeds, db.feeds.id.equalsExp(db.feedKeys.feedId)),
  ])..where(db.feedKeys.status.equalsValue(KeyStatus.retired).not());
  return query.watch().map((rows) {
    final followed = <String>{};
    final byFeed = <int, Set<String>>{};
    final pendingByFeed = <int, Set<String>>{};
    for (final row in rows) {
      final key = row.readTable(db.feedKeys);
      final feed = row.readTable(db.feeds);
      if (key.status == KeyStatus.pending) {
        (pendingByFeed[feed.id] ??= {}).add(key.key);
        continue;
      }
      (byFeed[feed.id] ??= {}).add(key.key);
      if (feed.followed) followed.add(key.key);
    }
    return TrustedKeys(
      followed: followed,
      byFeed: byFeed,
      pendingByFeed: pendingByFeed,
    );
  });
}
