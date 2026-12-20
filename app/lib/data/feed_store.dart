import 'dart:convert';

import 'package:drift/drift.dart';

import '../trust/integrity.dart';
import 'database.dart';
import 'subscribed_list.dart';

/// How the feed list is sorted (F2).
enum FeedSort {
  /// The feed with the newest item first.
  newest,
  title,
}

/// Why a feed shows a warning mark in the list (F2).
enum FeedWarning {
  /// Some stored items' signatures don't match or can't be checked.
  failedChecks,

  /// The feed names a key the person hasn't trusted yet (D16).
  keyChanged,

  /// The feed's version is one this FTL can't read (F6).
  unsupported,

  /// The feed has been failing to refresh for over a day.
  failing,

  /// A 1.1 feed whose history doesn't check out: a broken chain, a count
  /// going down, a rewrite with no record (D10).
  history,

  /// A 1.1 feed's identity key was rotated, and FTL followed it: shown
  /// until the person acknowledges it (CORE §9, PM §2.6).
  rotated,

  /// A 1.1 feed says it moved, but FTL won't follow: it may not be the
  /// same publisher (CORE §9).
  moveRefused,
}

/// A followed feed as the list shows it.
final class FeedListEntry implements HomeEntry {
  const FeedListEntry({
    required this.feed,
    required this.unread,
    required this.failedChecks,
    required this.pendingKey,
    this.problems = const [],
    this.notice,
  });

  /// Reads `sync_states.notice`.
  static Map<String, Object?>? decodeNotice(String? json) =>
      json == null ? null : (jsonDecode(json) as Map).cast<String, Object?>();

  final Feed feed;
  @override
  final int unread;
  final int failedChecks;
  final bool pendingKey;

  /// A 1.1 feed's problems from its last refresh, those that put a warning
  /// on the whole feed (D10).
  final List<FeedProblem> problems;

  /// What to tell the person about a 1.1 feed's move (`sync_states.notice`).
  final Map<String, Object?>? notice;

  /// The title to show: the feed's, or its host if it has none.
  @override
  String get displayTitle {
    final title = feed.title.trim();
    return title.isNotEmpty ? title : Uri.parse(feed.url).host;
  }

  @override
  DateTime? get lastChangeAt => feed.lastChangeAt;

  List<FeedWarning> warnings(DateTime now) => [
    if (failedChecks > 0) FeedWarning.failedChecks,
    if (pendingKey) FeedWarning.keyChanged,
    if (problems.isNotEmpty) FeedWarning.history,
    if (notice?['kind'] == 'rotation') FeedWarning.rotated,
    if (notice?['kind'] == 'refused') FeedWarning.moveRefused,
    if (feed.support == 'none') FeedWarning.unsupported,
    if (feed.lastError != null &&
        now.difference(feed.lastSuccessAt ?? feed.addedAt) >
            const Duration(days: 1))
      FeedWarning.failing,
  ];
}

/// Reading the feed list, and the changes it offers.
final class FeedStore {
  FeedStore(this._db);

  final AppDatabase _db;

  static const _sortKey = 'feeds.sort';

  /// Every followed feed, with its unread count and warning signals, kept
  /// up to date as the database changes.
  Stream<List<FeedListEntry>> watchFeedList(FeedSort sort) {
    final order = switch (sort) {
      FeedSort.newest => 'f.last_change_at IS NULL, f.last_change_at DESC, f.title COLLATE NOCASE',
      FeedSort.title => 'f.title COLLATE NOCASE, f.url',
    };
    return _db
        .customSelect(
          'SELECT f.*, '
          '(SELECT COUNT(*) FROM items i WHERE i.feed_id = f.id AND i.read = 0 '
          'AND i.removed_by_publisher = 0) AS unread, '
          "(SELECT COUNT(*) FROM items i WHERE i.feed_id = f.id AND i.signature_status <> 'valid' "
          'AND i.removed_by_publisher = 0) AS failed_checks, '
          "EXISTS (SELECT 1 FROM feed_keys k WHERE k.feed_id = f.id AND k.status = 'pending') "
          'AS pending_key, '
          '(SELECT s.problems_json FROM sync_states s WHERE s.feed_id = f.id) '
          'AS problems_json, '
          '(SELECT s.notice FROM sync_states s WHERE s.feed_id = f.id) '
          'AS notice '
          'FROM feeds f WHERE f.followed = 1 '
          'ORDER BY $order',
          readsFrom: {_db.feeds, _db.items, _db.feedKeys, _db.syncStates},
        )
        .watch()
        .map(
          (rows) => [
            for (final row in rows)
              FeedListEntry(
                feed: _db.feeds.map(row.data),
                unread: row.read<int>('unread'),
                failedChecks: row.read<int>('failed_checks'),
                pendingKey: row.read<bool>('pending_key'),
                problems: switch (row.readNullable<String>('problems_json')) {
                  final json? => feedProblems(decodeProblems(json)),
                  null => const [],
                },
                notice: FeedListEntry.decodeNotice(
                  row.readNullable<String>('notice'),
                ),
              ),
          ],
        );
  }

  /// Every subscribed feed list (D42).
  Stream<List<FeedList>> watchLists() => _db.select(_db.feedLists).watch();

  /// A subscribed feed list (D42).
  Stream<FeedList?> watchList(int id) => (_db.select(
    _db.feedLists,
  )..where((l) => l.id.equals(id))).watchSingleOrNull();

  /// A 1.1 feed's state from its last refresh; null for a 1.0 feed.
  Stream<SyncState?> watchSyncState(int feedId) => (_db.select(
    _db.syncStates,
  )..where((s) => s.feedId.equals(feedId))).watchSingleOrNull();

  /// The known feed at any of [urls]: followed, or kept for its starred
  /// items (D14).
  Future<Feed?> findByUrl(Iterable<Uri> urls) async {
    final texts = {for (final u in urls) '$u'};
    final rows = await (_db.select(
      _db.feeds,
    )..where((f) => f.url.isIn(texts))).get();
    return rows.where((f) => f.followed).firstOrNull ?? rows.firstOrNull;
  }

  /// The known 1.1 feed of the identity with fingerprint [fingerprint]
  /// (`b3:<hex>`), wherever it's served: a feed root's last segment is its
  /// fingerprint (CORE §5.1), so the same feed at another address is
  /// recognised (F1).
  Future<Feed?> findByFingerprint(String fingerprint) async {
    final hex = fingerprint.startsWith('b3:')
        ? fingerprint.substring(3)
        : fingerprint;
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(hex)) return null;
    final rows = await (_db.select(
      _db.feeds,
    )..where((f) => f.url.like('%/$hex/feed.ansybl'))).get();
    return rows.where((f) => f.followed).firstOrNull ?? rows.firstOrNull;
  }

  /// Every trusted key of every followed feed, for labelling items (D12).
  Future<Set<String>> trustedKeysOfFollowedFeeds() async {
    final query =
        _db.select(_db.feedKeys).join([
          innerJoin(_db.feeds, _db.feeds.id.equalsExp(_db.feedKeys.feedId)),
        ])..where(
          _db.feeds.followed.equals(true) &
              _db.feedKeys.status.equalsValue(KeyStatus.trusted),
        );
    return {
      for (final row in await query.get()) row.readTable(_db.feedKeys).key,
    };
  }

  /// Stops following a feed: deletes its items except starred ones, which
  /// stay with the feed's name and keys, so they stay verified (D14, D12).
  /// The feed row and its keys go too when nothing is starred.
  Future<void> unfollow(int feedId) => _db.transaction(() async {
    await (_db.delete(
      _db.items,
    )..where((i) => i.feedId.equals(feedId) & i.starred.equals(false))).go();
    final starred = await (_db.select(
      _db.items,
    )..where((i) => i.feedId.equals(feedId))).get();
    if (starred.isEmpty) {
      await (_db.delete(
        _db.feedKeys,
      )..where((k) => k.feedId.equals(feedId))).go();
      await (_db.delete(_db.feeds)..where((f) => f.id.equals(feedId))).go();
    } else {
      await (_db.update(_db.feeds)..where((f) => f.id.equals(feedId))).write(
        const FeedsCompanion(
          followed: Value(false),
          etag: Value(null),
          lastModified: Value(null),
          failureCount: Value(0),
          nextAttemptAt: Value(null),
        ),
      );
    }
  });

  /// **Trust the new key** (D16): the key the feed names now, its newest
  /// pending one, becomes trusted; the old trusted key and any other
  /// pending ones are retired. Its items signed with it become verified.
  Future<void> trustNewKey(int feedId) => _db.transaction(() async {
    final pending =
        await (_db.select(_db.feedKeys)
              ..where(
                (k) =>
                    k.feedId.equals(feedId) &
                    k.status.equalsValue(KeyStatus.pending),
              )
              ..orderBy([(k) => OrderingTerm.desc(k.lastSeenAt)]))
            .get();
    if (pending.isEmpty) return;
    await (_db.update(_db.feedKeys)..where(
          (k) => k.feedId.equals(feedId) & k.id.equals(pending.first.id).not(),
        ))
        .write(const FeedKeysCompanion(status: Value(KeyStatus.retired)));
    await (_db.update(_db.feedKeys)
          ..where((k) => k.id.equals(pending.first.id)))
        .write(const FeedKeysCompanion(status: Value(KeyStatus.trusted)));
  });

  /// A feed's trusted key and the newest pending one, for asking the person
  /// before trusting it (D16).
  Future<({String? trusted, String? pending})> keysOf(int feedId) async {
    final keys =
        await (_db.select(_db.feedKeys)
              ..where((k) => k.feedId.equals(feedId))
              ..orderBy([(k) => OrderingTerm.desc(k.lastSeenAt)]))
            .get();
    String? first(KeyStatus status) =>
        keys.where((k) => k.status == status).firstOrNull?.key;
    return (
      trusted: first(KeyStatus.trusted),
      pending: first(KeyStatus.pending),
    );
  }

  Stream<FeedSort> watchSort() =>
      (_db.select(
        _db.settings,
      )..where((s) => s.key.equals(_sortKey))).watchSingleOrNull().map(
        (row) => FeedSort.values.asNameMap()[row?.value] ?? FeedSort.newest,
      );

  Future<void> setSort(FeedSort sort) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(
        SettingsCompanion.insert(key: _sortKey, value: sort.name),
      );
}
