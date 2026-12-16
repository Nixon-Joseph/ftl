import 'dart:convert';

import 'package:ansybl/ansybl.dart' as a;
import 'package:drift/drift.dart';

import 'database.dart';

/// Backoff after consecutive failures: 15 min, 1 h, 6 h, then daily (F3).
Duration backoffAfter(int failures) => switch (failures) {
  <= 0 => Duration.zero,
  1 => const Duration(minutes: 15),
  2 => const Duration(hours: 1),
  3 => const Duration(hours: 6),
  _ => const Duration(days: 1),
};

/// Writes fetch and read results to the database, one transaction each.
final class FeedWriter {
  FeedWriter(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Stores a feed that was read: its fields, its key, and its items.
  ///
  /// With [feedId], updates that feed; without, adds it as followed, with its
  /// key trusted (first use). Returns the feed's id.
  Future<int> saveRead({
    int? feedId,
    required Uri url,
    required a.Feed feed,
    required a.VersionInfo version,
    required List<a.ItemCheck> checks,
    String? etag,
    String? lastModified,
  }) {
    assert(checks.length == feed.items.length);
    final now = _clock();
    return _db.transaction(() async {
      final fields = FeedsCompanion(
        url: Value('$url'),
        followed: const Value(true),
        versionText: Value(version.declaredText),
        support: Value(version.support.name),
        title: Value(feed.title),
        description: Value(feed.description),
        iconUrl: Value(feed.icon),
        homePageUrl: Value(feed.homePageUrl),
        language: Value(feed.language),
        authorName: Value(feed.author.name),
        authorUrl: Value(feed.author.url),
        authorAvatar: Value(feed.author.avatar),
        notesJson: Value(
          jsonEncode([
            for (final n in feed.notes) {'path': n.path, 'message': n.message},
          ]),
        ),
        etag: Value(etag),
        lastModified: Value(lastModified),
        lastFetchAt: Value(now),
        lastSuccessAt: Value(now),
        lastError: const Value(null),
        lastErrorMessage: const Value(null),
        failureCount: const Value(0),
        nextAttemptAt: const Value(null),
        unsupportedByAppVersion: const Value(null),
      );

      final int id;
      if (feedId == null) {
        id = await _db
            .into(_db.feeds)
            .insert(fields.copyWith(addedAt: Value(now)));
      } else {
        id = feedId;
        await (_db.update(
          _db.feeds,
        )..where((f) => f.id.equals(id))).write(fields);
      }

      final key = feed.author.publicKey;
      if (key != null) await _recordKey(id, key.encoded, now);

      DateTime? newestChange;
      for (final (i, item) in feed.items.indexed) {
        final changedAt = await _upsertItem(id, item, checks[i], now);
        if (changedAt != null &&
            (newestChange == null || changedAt.isAfter(newestChange))) {
          newestChange = changedAt;
        }
      }
      if (newestChange != null) {
        await (_db.update(_db.feeds)..where((f) => f.id.equals(id))).write(
          FeedsCompanion(lastChangeAt: Value(newestChange)),
        );
      }
      return id;
    });
  }

  /// Follows a feed of a version this FTL can't read yet (F1, F6): stored
  /// by address alone, to be read after FTL updates. With [feedId], follows
  /// a feed kept for its starred items again (D14). Returns the feed's id.
  Future<int> followNotSupported({
    int? feedId,
    required Uri url,
    required a.VersionInfo version,
    required String appVersion,
  }) async {
    final now = _clock();
    final int id;
    if (feedId == null) {
      id = await _db
          .into(_db.feeds)
          .insert(FeedsCompanion.insert(url: '$url', addedAt: now));
    } else {
      id = feedId;
      await (_db.update(_db.feeds)..where((f) => f.id.equals(id))).write(
        FeedsCompanion(url: Value('$url'), followed: const Value(true)),
      );
    }
    await saveNotSupported(
      feedId: id,
      version: version,
      appVersion: appVersion,
    );
    return id;
  }

  /// A feed of a version this FTL can't read: remembered with the app
  /// version, so it's tried again only after FTL updates (F6).
  Future<void> saveNotSupported({
    required int feedId,
    required a.VersionInfo version,
    required String appVersion,
  }) => (_db.update(_db.feeds)..where((f) => f.id.equals(feedId))).write(
    FeedsCompanion(
      versionText: Value(version.declaredText),
      support: Value(version.support.name),
      lastFetchAt: Value(_clock()),
      lastSuccessAt: Value(_clock()),
      lastError: const Value(null),
      lastErrorMessage: const Value(null),
      failureCount: const Value(0),
      nextAttemptAt: const Value(null),
      unsupportedByAppVersion: Value(appVersion),
    ),
  );

  /// A 304: nothing changed, and nothing is parsed (F3).
  Future<void> saveNotModified({required int feedId}) {
    final now = _clock();
    return (_db.update(_db.feeds)..where((f) => f.id.equals(feedId))).write(
      FeedsCompanion(
        lastFetchAt: Value(now),
        lastSuccessAt: Value(now),
        lastError: const Value(null),
        lastErrorMessage: const Value(null),
        failureCount: const Value(0),
        nextAttemptAt: const Value(null),
      ),
    );
  }

  /// A failure: backoff grows, and stored items are never touched (F3).
  Future<void> saveFailure({
    required int feedId,
    required String error,
    required String message,
  }) => _db.transaction(() async {
    final feed = await (_db.select(
      _db.feeds,
    )..where((f) => f.id.equals(feedId))).getSingle();
    final failures = feed.failureCount + 1;
    final now = _clock();
    await (_db.update(_db.feeds)..where((f) => f.id.equals(feedId))).write(
      FeedsCompanion(
        lastFetchAt: Value(now),
        lastError: Value(error),
        lastErrorMessage: Value(message),
        failureCount: Value(failures),
        nextAttemptAt: Value(now.add(backoffAfter(failures))),
      ),
    );
  });

  /// The feed has moved for good (a permanent redirect, F3). Ignored if
  /// another known feed already has that address.
  Future<void> moveFeed({required int feedId, required Uri to}) async {
    final taken = await (_db.select(
      _db.feeds,
    )..where((f) => f.url.equals('$to'))).getSingleOrNull();
    if (taken != null) return;
    await (_db.update(_db.feeds)..where((f) => f.id.equals(feedId))).write(
      FeedsCompanion(url: Value('$to')),
    );
  }

  /// The first key a feed names is trusted; a different one later is
  /// pending until the person trusts it (D16).
  Future<void> _recordKey(int feedId, String key, DateTime now) async {
    final known = await (_db.select(
      _db.feedKeys,
    )..where((k) => k.feedId.equals(feedId))).get();
    final existing = known.where((k) => k.key == key).firstOrNull;
    if (existing != null) {
      await (_db.update(_db.feedKeys)..where((k) => k.id.equals(existing.id)))
          .write(FeedKeysCompanion(lastSeenAt: Value(now)));
      return;
    }
    await _db
        .into(_db.feedKeys)
        .insert(
          FeedKeysCompanion.insert(
            feedId: feedId,
            key: key,
            status: known.any((k) => k.status == KeyStatus.trusted)
                ? KeyStatus.pending
                : KeyStatus.trusted,
            firstSeenAt: now,
            lastSeenAt: now,
          ),
        );
  }

  /// Inserts or updates one item. Returns when it changed (its published
  /// date, or now) if it's new or its signed content changed; else `null`.
  Future<DateTime?> _upsertItem(
    int feedId,
    a.Item item,
    a.ItemCheck check,
    DateTime now,
  ) async {
    final existing =
        await (_db.select(
              _db.items,
            )..where((i) => i.feedId.equals(feedId) & i.itemId.equals(item.id)))
            .getSingleOrNull();

    final fields = ItemsCompanion(
      url: Value(item.url),
      title: Value(item.title),
      summary: Value(item.summary),
      contentText: Value(item.contentText),
      contentHtml: Value(item.contentHtml),
      contentMarkdown: Value(item.contentMarkdown),
      datePublished: Value(item.datePublished),
      published: Value(item.published),
      modified: Value(item.modified),
      authorName: Value(item.author?.name),
      authorKey: Value(item.author?.publicKeyText),
      authorUrl: Value(item.author?.url),
      authorAvatar: Value(item.author?.avatar),
      inReplyTo: Value(item.inReplyTo),
      tagsJson: Value(jsonEncode(item.tags)),
      attachmentsJson: Value(
        jsonEncode(
          item.raw['attachments'] is List ? item.raw['attachments'] : const [],
        ),
      ),
      interactionsJson: Value(
        item.raw['interactions'] is Map
            ? jsonEncode(item.raw['interactions'])
            : null,
      ),
      raw: Value(jsonEncode(item.raw)),
      signature: Value(item.signatureText),
      signatureStatus: Value(check.status),
      signedBy: Value(check.key?.encoded),
      keyFromItem: Value(check.keyFromItem),
      checkProblem: Value(check.problem),
      updatedAt: Value(now),
    );

    if (existing == null) {
      await _db
          .into(_db.items)
          .insert(
            fields.copyWith(
              feedId: Value(feedId),
              itemId: Value(item.id),
              firstSeenAt: Value(now),
            ),
          );
      return item.published ?? now;
    }

    // Unread again only when the signed content changed (F4); a new
    // signature is the sign of that.
    final signedChange = existing.signature != item.signatureText;
    await (_db.update(_db.items)..where((i) => i.id.equals(existing.id))).write(
      signedChange ? fields.copyWith(read: const Value(false)) : fields,
    );
    return signedChange ? now : null;
  }
}
