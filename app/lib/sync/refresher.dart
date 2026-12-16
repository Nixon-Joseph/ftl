import 'dart:async';

import 'package:ansybl/ansybl.dart' hide Feed;

import '../data/database.dart';
import '../data/feed_writer.dart';
import 'loader.dart';

/// Why a refresh runs (F3).
enum RefreshTrigger {
  /// Opening the app: only feeds not fetched for 15 minutes, respecting
  /// backoff.
  appOpen,

  /// Pull to refresh: every feed, now.
  pull,
}

/// What refreshing one feed came to.
enum RefreshResult { updated, notModified, notSupported, failed }

/// Decides which feeds to refresh and stores what comes back (F3).
///
/// At most [concurrency] feeds are fetched at once; one feed failing never
/// stops the others. No background refreshing (D24): the app calls
/// [refreshAll] on open and on pull.
final class Refresher {
  Refresher({
    required AppDatabase db,
    required this._loader,
    required this.appVersion,
    DateTime Function()? clock,
    this.concurrency = 4,
  }) : _db = db,
       _clock = clock ?? DateTime.now,
       _writer = FeedWriter(db, clock: clock);

  final AppDatabase _db;
  final FeedLoader _loader;
  final FeedWriter _writer;
  final DateTime Function() _clock;

  /// The running FTL version: a feed it couldn't read waits for another.
  final String appVersion;
  final int concurrency;

  static const staleAfter = Duration(minutes: 15);

  /// Whether [feed] should be fetched now.
  bool isDue(Feed feed, RefreshTrigger trigger) {
    if (!feed.followed) return false;
    if (feed.unsupportedByAppVersion == appVersion) return false;
    if (trigger == RefreshTrigger.pull) return true;
    final now = _clock();
    final next = feed.nextAttemptAt;
    if (next != null && next.isAfter(now)) return false;
    final last = feed.lastFetchAt;
    return last == null || now.difference(last) >= staleAfter;
  }

  /// Refreshes every due feed, [concurrency] at a time.
  Future<Map<int, RefreshResult>> refreshAll(RefreshTrigger trigger) async {
    final due = (await _db.select(_db.feeds).get())
        .where((f) => isDue(f, trigger))
        .toList();
    final results = <int, RefreshResult>{};
    var next = 0;
    Future<void> worker() async {
      while (next < due.length) {
        final feed = due[next++];
        results[feed.id] = await refresh(feed);
      }
    }

    await Future.wait([for (var i = 0; i < concurrency; i++) worker()]);
    return results;
  }

  /// Fetches one feed and stores the outcome. Never throws for a feed's
  /// sake: a problem is stored as the feed's failure.
  Future<RefreshResult> refresh(Feed feed) async {
    try {
      final outcome = await _loader.load(
        Uri.parse(feed.url),
        etag: feed.etag,
        lastModified: feed.lastModified,
      );
      switch (outcome) {
        case LoadFailed(:final failure):
          await _writer.saveFailure(
            feedId: feed.id,
            error: failure.error.name,
            message: failure.message,
          );
          return RefreshResult.failed;
        case LoadNotModified(:final permanentUrl):
          if (permanentUrl != null) {
            await _writer.moveFeed(feedId: feed.id, to: permanentUrl);
          }
          await _writer.saveNotModified(feedId: feed.id);
          return RefreshResult.notModified;
        case Loaded(:final fetch, :final checked):
          if (fetch.permanentUrl != null) {
            await _writer.moveFeed(feedId: feed.id, to: fetch.permanentUrl!);
          }
          switch (checked.result) {
            case FeedUnreadable(:final kind, :final reason):
              await _writer.saveFailure(
                feedId: feed.id,
                error: kind.name,
                message: reason,
              );
              return RefreshResult.failed;
            case FeedNotSupported(:final version):
              await _writer.saveNotSupported(
                feedId: feed.id,
                version: version,
                appVersion: appVersion,
              );
              return RefreshResult.notSupported;
            case FeedRead(:final version, feed: final read):
              final current = await (_db.select(
                _db.feeds,
              )..where((f) => f.id.equals(feed.id))).getSingle();
              await _writer.saveRead(
                feedId: feed.id,
                url: Uri.parse(current.url),
                feed: read,
                version: version,
                checks: checked.checks,
                etag: fetch.etag,
                lastModified: fetch.lastModified,
              );
              return RefreshResult.updated;
          }
      }
    } on Object catch (e) {
      // A bug for one feed must not stop the others; keep it visible.
      await _writer.saveFailure(
        feedId: feed.id,
        error: 'internal',
        message: '$e',
      );
      return RefreshResult.failed;
    }
  }
}
