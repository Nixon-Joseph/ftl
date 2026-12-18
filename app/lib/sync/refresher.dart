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
enum RefreshResult {
  updated,
  notModified,
  notSupported,
  failed,

  /// The phone couldn't reach anything: nothing was stored for the feed,
  /// so being offline never counts as the feed failing (F10).
  offline,
}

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
  ///
  /// When every feed fails to connect, the phone is taken to be offline:
  /// each is [RefreshResult.offline] and nothing is stored (F10). When some
  /// feeds answer, the others' connection failures are stored as failures.
  Future<Map<int, RefreshResult>> refreshAll(RefreshTrigger trigger) async {
    final due = (await _db.select(_db.feeds).get())
        .where((f) => isDue(f, trigger))
        .toList();
    final results = <int, RefreshResult>{};
    final unreachable = <int, String>{};
    var next = 0;
    Future<void> worker() async {
      while (next < due.length) {
        final feed = due[next++];
        results[feed.id] = await _refresh(
          feed,
          onUnreachable: (message) => unreachable[feed.id] = message,
        );
      }
    }

    await Future.wait([for (var i = 0; i < concurrency; i++) worker()]);
    final online = results.values.any((r) => r != RefreshResult.offline);
    if (online) {
      for (final MapEntry(key: id, value: message) in unreachable.entries) {
        await _writer.saveFailure(
          feedId: id,
          error: FetchError.network.name,
          message: message,
        );
        results[id] = RefreshResult.failed;
      }
    }
    return results;
  }

  /// Fetches one feed and stores the outcome. A connection failure is
  /// [RefreshResult.offline] and stores nothing: with one feed there's no
  /// telling a dead server from no connection, and the next refresh of
  /// every feed sorts it out.
  Future<RefreshResult> refresh(Feed feed) =>
      _refresh(feed, onUnreachable: (_) {});

  /// Fetches one feed and stores the outcome, except a connection failure,
  /// which goes to [onUnreachable]. Never throws for a feed's sake: any
  /// other problem is stored as the feed's failure.
  Future<RefreshResult> _refresh(
    Feed feed, {
    required void Function(String message) onUnreachable,
  }) async {
    try {
      final outcome = await _loader.load(
        Uri.parse(feed.url),
        etag: feed.etag,
        lastModified: feed.lastModified,
      );
      switch (outcome) {
        case LoadFailed(:final failure)
            when failure.error == FetchError.network:
          onUnreachable(failure.message);
          return RefreshResult.offline;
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
