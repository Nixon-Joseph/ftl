import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

/// How a subscribed list's items are sorted (D43).
enum ItemSort { newest, oldest }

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
  static const _itemSortKey = 'lists.itemSort';

  /// Items newest first, unless [sort] says otherwise: of the feeds
  /// [feedIds] (one feed, or a subscribed list's), or of every followed feed
  /// when it's null (the **All** timeline, D13). With [starredOnly], every
  /// starred item, of followed feeds or not (the **Starred** tab, F9, D14).
  /// Items removed by their publisher (Phase 6) are left out.
  Stream<List<ItemEntry>> watchItems({
    List<int>? feedIds,
    bool unreadOnly = false,
    bool starredOnly = false,
    ItemSort sort = ItemSort.newest,
  }) {
    final mode = sort == ItemSort.newest ? OrderingMode.desc : OrderingMode.asc;
    final date = coalesce([_db.items.published, _db.items.firstSeenAt]);
    final query = _db.select(_db.items).join([
      innerJoin(_db.feeds, _db.feeds.id.equalsExp(_db.items.feedId)),
    ]);
    query
      ..where(
        _db.items.removedByPublisher.equals(false) &
            (starredOnly
                ? _db.items.starred.equals(true)
                : feedIds == null
                ? _db.feeds.followed.equals(true)
                : _db.items.feedId.isIn(feedIds)) &
            (unreadOnly ? _db.items.read.equals(false) : const Constant(true)),
      )
      ..orderBy([
        OrderingTerm(expression: date, mode: mode),
        OrderingTerm(expression: _db.items.id, mode: mode),
      ]);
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

  /// How many starred items their publisher has removed since (F5): they
  /// leave Starred, and a note there says so.
  Stream<int> watchRemovedStarred() {
    final count = _db.items.id.count();
    return (_db.selectOnly(_db.items)
          ..addColumns([count])
          ..where(
            _db.items.starred.equals(true) &
                _db.items.removedByPublisher.equals(true),
          ))
        .map((row) => row.read(count) ?? 0)
        .watchSingle();
  }

  /// Dismisses the note: unstars the removed items, which takes them, and
  /// a feed no longer followed kept only for them, away (D14).
  Future<void> dismissRemovedStarred() async {
    final removed =
        await (_db.select(_db.items)..where(
              (i) => i.starred.equals(true) & i.removedByPublisher.equals(true),
            ))
            .get();
    for (final item in removed) {
      await setStarred(item.id, starred: false);
    }
  }

  /// The chunk **Load older** reads next for a 1.1 feed: the one before
  /// the oldest held; null when there's none, or for a 1.0 feed (F5).
  Stream<int?> watchOlderChunk(int feedId) =>
      (_db.select(
        _db.syncStates,
      )..where((s) => s.feedId.equals(feedId))).watchSingleOrNull().map((row) {
        if (row == null) return null;
        final oldest = (jsonDecode(row.stateJson) as Map)['oldest_seq'];
        return oldest is int && oldest > 0 ? oldest - 1 : null;
      });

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

  /// Marks one item read or unread (F9).
  Future<void> setRead(int id, {required bool read}) => (_db.update(
    _db.items,
  )..where((i) => i.id.equals(id))).write(ItemsCompanion(read: Value(read)));

  /// Marks every unread item read: of the feeds [feedIds], or of every
  /// followed feed (All). Returns the items it changed, for Undo.
  Future<List<int>> markAllRead({List<int>? feedIds}) =>
      _db.transaction(() async {
        final query =
            _db.select(_db.items).join([
              innerJoin(_db.feeds, _db.feeds.id.equalsExp(_db.items.feedId)),
            ])..where(
              _db.items.read.equals(false) &
                  _db.items.removedByPublisher.equals(false) &
                  (feedIds == null
                      ? _db.feeds.followed.equals(true)
                      : _db.items.feedId.isIn(feedIds)),
            );
        final ids = [
          for (final row in await query.get()) row.readTable(_db.items).id,
        ];
        await (_db.update(_db.items)..where((i) => i.id.isIn(ids))).write(
          const ItemsCompanion(read: Value(true)),
        );
        return ids;
      });

  /// Marks [ids] unread again: Undo for [markAllRead].
  Future<void> markUnread(List<int> ids) =>
      (_db.update(_db.items)..where((i) => i.id.isIn(ids))).write(
        const ItemsCompanion(read: Value(false)),
      );

  /// Stars or unstars an item (F9). Unstarring the last starred item of a
  /// feed no longer followed removes it, and the feed with it (D14): they
  /// were kept only for the star.
  Future<void> setStarred(int id, {required bool starred}) => _db.transaction(
    () async {
      await (_db.update(_db.items)..where((i) => i.id.equals(id))).write(
        ItemsCompanion(starred: Value(starred)),
      );
      if (starred) return;
      final row = await (_db.select(_db.items).join([
        innerJoin(_db.feeds, _db.feeds.id.equalsExp(_db.items.feedId)),
      ])..where(_db.items.id.equals(id))).getSingleOrNull();
      if (row == null) return;
      final feed = row.readTable(_db.feeds);
      if (feed.followed) return;
      await (_db.delete(_db.items)..where((i) => i.id.equals(id))).go();
      final left = await (_db.select(
        _db.items,
      )..where((i) => i.feedId.equals(feed.id))).get();
      if (left.isEmpty) {
        await (_db.delete(_db.feeds)..where((f) => f.id.equals(feed.id))).go();
      }
    },
  );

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

  /// How subscribed lists sort their items: one setting for every list
  /// (D43).
  Stream<ItemSort> watchItemSort() =>
      (_db.select(
        _db.settings,
      )..where((s) => s.key.equals(_itemSortKey))).watchSingleOrNull().map(
        (row) => ItemSort.values.asNameMap()[row?.value] ?? ItemSort.newest,
      );

  Future<void> setItemSort(ItemSort sort) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _itemSortKey, value: sort.name),
      );

  Future<void> setUnreadOnly(bool value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _unreadOnlyKey, value: '$value'),
      );
}
