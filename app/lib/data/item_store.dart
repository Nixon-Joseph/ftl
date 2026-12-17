import 'package:drift/drift.dart';

import 'database.dart';

/// An item as the lists show it, with the feed it belongs to (F8).
final class ItemEntry {
  const ItemEntry({required this.item, required this.feed});

  final Item item;
  final Feed feed;

  /// When the item was published, or first seen if it gives no date.
  DateTime get date => item.published ?? item.firstSeenAt;

  /// The feed's title, or its host if it has none.
  String get feedTitle {
    final title = feed.title.trim();
    return title.isNotEmpty ? title : Uri.parse(feed.url).host;
  }
}

/// Reading items: one feed's, or every followed feed's together (F8).
final class ItemStore {
  ItemStore(this._db);

  final AppDatabase _db;

  static const _unreadOnlyKey = 'items.unreadOnly';

  /// Items newest first: of the feed [feedId], or of every followed feed
  /// when it's null (the **All** timeline, D13). Items removed by their
  /// publisher (Phase 6) are left out.
  Stream<List<ItemEntry>> watchItems({int? feedId, bool unreadOnly = false}) {
    final date = coalesce([_db.items.published, _db.items.firstSeenAt]);
    final query = _db.select(_db.items).join([
      innerJoin(_db.feeds, _db.feeds.id.equalsExp(_db.items.feedId)),
    ]);
    query
      ..where(
        _db.items.removedByPublisher.equals(false) &
            (feedId == null
                ? _db.feeds.followed.equals(true)
                : _db.items.feedId.equals(feedId)) &
            (unreadOnly ? _db.items.read.equals(false) : const Constant(true)),
      )
      ..orderBy([OrderingTerm.desc(date), OrderingTerm.desc(_db.items.id)]);
    return query.watch().map(
      (rows) => [
        for (final row in rows)
          ItemEntry(
            item: row.readTable(_db.items),
            feed: row.readTable(_db.feeds),
          ),
      ],
    );
  }

  /// One item with its feed, kept up to date; null once it's gone.
  Stream<ItemEntry?> watchItem(int id) {
    final query = _db.select(_db.items).join([
      innerJoin(_db.feeds, _db.feeds.id.equalsExp(_db.items.feedId)),
    ])..where(_db.items.id.equals(id));
    return query.watchSingleOrNull().map(
      (row) => row == null
          ? null
          : ItemEntry(
              item: row.readTable(_db.items),
              feed: row.readTable(_db.feeds),
            ),
    );
  }

  /// One feed, kept up to date; null once it's gone.
  Stream<Feed?> watchFeed(int feedId) => (_db.select(
    _db.feeds,
  )..where((f) => f.id.equals(feedId))).watchSingleOrNull();

  /// Whether lists show unread items only; one setting for a feed's screen
  /// and **All** alike (F8).
  Stream<bool> watchUnreadOnly() =>
      (_db.select(_db.settings)..where((s) => s.key.equals(_unreadOnlyKey)))
          .watchSingleOrNull()
          .map((row) => row?.value == 'true');

  Future<void> setUnreadOnly(bool value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _unreadOnlyKey, value: '$value'),
      );
}
