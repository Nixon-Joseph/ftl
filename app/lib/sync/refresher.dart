import 'dart:async';
import 'dart:convert';

import 'package:ansybl/ansybl.dart' hide Feed;
import 'package:drift/drift.dart' show Value;

import '../data/database.dart';
import '../data/feed_writer.dart';
import '../data/subscribed_list.dart';
import 'list_follower.dart';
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
    this._lists,
  }) : _db = db,
       _clock = clock ?? DateTime.now,
       _writer = FeedWriter(db, clock: clock);

  final AppDatabase _db;

  /// Subscribed feed lists, kept in step daily (D42).
  final ListFollower? _lists;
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
    try {
      await _lists?.refreshLists();
    } on Object {
      // A list that can't be read keeps its feeds as they are.
    }
    final due = (await _db.select(_db.feeds).get())
        .where((f) => isDue(f, trigger))
        .toList();
    return _refreshMany(due);
  }

  /// Pull to refresh on a subscribed list (D43): reads the list again, then
  /// refreshes each of its feeds, as [refreshAll] does.
  Future<Map<int, RefreshResult>> refreshList(int listId) async {
    try {
      await _lists?.refreshLists(force: true, only: listId);
    } on Object {
      // A list that can't be read keeps its feeds as they are.
    }
    final list = await (_db.select(
      _db.feedLists,
    )..where((l) => l.id.equals(listId))).getSingleOrNull();
    if (list == null) return const {};
    return _refreshMany([
      for (final f in await _db.select(_db.feeds).get())
        if (feedInList(f, list) && isDue(f, RefreshTrigger.pull)) f,
    ]);
  }

  Future<Map<int, RefreshResult>> _refreshMany(List<Feed> due) async {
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
      final held = await (_db.select(
        _db.syncStates,
      )..where((s) => s.feedId.equals(feed.id))).getSingleOrNull();
      if (held != null) {
        return await _poll11(feed, held, onUnreachable: onUnreachable);
      }
      final outcome = await _loader.load(
        Uri.parse(feed.url),
        etag: feed.etag,
        lastModified: feed.lastModified,
      );
      switch (outcome) {
        case LoadedList():
          await _writer.saveFailure(
            feedId: feed.id,
            error: 'notAnsybl',
            message: 'This address now serves a feed list, not a feed',
          );
          return RefreshResult.failed;
        case Loaded11(:final read):
          // The address now holds a 1.1 manifest: the feed moved on to 1.1
          // and is polled as one from now on.
          await _writer.saveRead11(feedId: feed.id, read: read);
          return RefreshResult.updated;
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
            case FeedIsList():
              await _writer.saveFailure(
                feedId: feed.id,
                error: 'notAnsybl',
                message: 'This address now serves a feed list, not a feed',
              );
              return RefreshResult.failed;
            case FeedIsRoot11():
              await _writer.saveFailure(
                feedId: feed.id,
                error: 'notAnsybl',
                message: "Couldn't read the 1.1 feed root this manifest names",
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

  /// Checks the move a 1.1 feed announced when it was first read, as on
  /// adding it: right away, not at the next daily manifest fetch.
  Future<void> moveAfterFollow(int feedId, SyncChecked read) async {
    if (read.movedTo == null) return;
    final held = await (_db.select(
      _db.syncStates,
    )..where((s) => s.feedId.equals(feedId))).getSingleOrNull();
    if (held != null) await _move11(feedId, held, read);
  }

  /// A followed 1.1 feed announced a move (CORE §9): followed when
  /// `resolveMove` allows, refused and told otherwise. A refused move is
  /// checked again only when the manifest is fetched again (daily) or the
  /// target changes; a move that couldn't be checked, next refresh.
  Future<void> _move11(int feedId, SyncState before, SyncChecked read) async {
    final notice = switch (before.notice) {
      final json? => (jsonDecode(json) as Map).cast<String, Object?>(),
      null => const <String, Object?>{},
    };
    if (notice['kind'] == 'refused' &&
        notice['to'] == read.movedTo &&
        read.manifest == null) {
      return;
    }
    final checked = await _loader.checkMove11(read.state);
    if (checked == null || checked.failure != null) return;
    final decision = checked.decision;
    if (decision.follow && checked.target != null) {
      final moved = await _writer.applyMove11(
        feedId: feedId,
        decision: decision,
        target: checked.target!,
        oldIdentity: read.state.identity,
      );
      if (moved) return;
      await _writer.refuseMove11(
        feedId: feedId,
        decision: MoveDecision(
          kind: decision.kind,
          to: decision.to,
          follow: false,
          reason: 'You already follow the new address as another feed',
        ),
      );
      return;
    }
    await _writer.refuseMove11(feedId: feedId, decision: decision);
  }

  /// **Load older** for a 1.1 feed (F5): reads the sealed chunk before the
  /// oldest held and stores its items. Returns how many were new, or why
  /// nothing was stored: it couldn't be fetched, or doesn't check out.
  Future<({int added, String? problem})> loadOlder(int feedId) async {
    final held = await (_db.select(
      _db.syncStates,
    )..where((s) => s.feedId.equals(feedId))).getSingleOrNull();
    if (held == null) return (added: 0, problem: null);
    final json = (jsonDecode(held.stateJson) as Map).cast<String, Object?>();
    final oldest = json['oldest_seq'];
    if (oldest is! int || oldest <= 0) return (added: 0, problem: null);
    final state = FeedSync11.fromJson(
      (json['sync']! as Map).cast<String, Object?>(),
    );
    final seq = oldest - 1;
    final result = await _loader.loadOlder11(state, seq);
    switch (result) {
      case SyncChecked(:final problems) when problems.isNotEmpty:
        final first = problems.first;
        return (
          added: 0,
          problem:
              "The older items don't check out: ${first.message} "
              '(${first.where})',
        );
      case SyncChecked():
        final added = await _writer.saveOlder11(
          feedId: feedId,
          seq: seq,
          read: result,
        );
        return (added: added, problem: null);
      case SyncFailed(:final failure):
        return (
          added: 0,
          problem: "Couldn't load older items: ${failure.message}",
        );
      case SyncUnchanged() || SyncIsFeed10() || SyncNotAFeed():
        return (added: 0, problem: "Couldn't load older items");
    }
  }

  /// Polls a followed 1.1 feed (F5): the head with `If-None-Match`, and only
  /// what's new. An integrity problem is stored as the feed's warning and
  /// its state isn't moved on (D10, CHUNK §13).
  Future<RefreshResult> _poll11(
    Feed feed,
    SyncState held, {
    required void Function(String message) onUnreachable,
  }) async {
    final json = (jsonDecode(held.stateJson) as Map).cast<String, Object?>();
    final state = FeedSync11.fromJson(
      (json['sync']! as Map).cast<String, Object?>(),
    );
    final result = await _loader.poll11(state);
    switch (result) {
      case SyncUnchanged():
        await _writer.saveNotModified(feedId: feed.id);
        return RefreshResult.notModified;
      case SyncChecked():
        await _writer.saveRead11(feedId: feed.id, read: result);
        if (result.movedTo != null) await _move11(feed.id, held, result);
        return RefreshResult.updated;
      case SyncFailed(:final failure) when failure.error == FetchError.network:
        onUnreachable(failure.message);
        return RefreshResult.offline;
      case SyncFailed(:final path, :final failure):
        await _writer.saveFailure(
          feedId: feed.id,
          error: failure.error.name,
          message: '$path: ${failure.message}',
        );
        return RefreshResult.failed;
      case SyncIsFeed10():
        // Back to one 1.0 document: read it as 1.0 from now on.
        await _writer.forget11(feedId: feed.id);
        final current = await (_db.select(
          _db.feeds,
        )..where((f) => f.id.equals(feed.id))).getSingle();
        return _refresh(
          current.copyWith(
            etag: const Value(null),
            lastModified: const Value(null),
          ),
          onUnreachable: onUnreachable,
        );
      case SyncNotAFeed():
        await _writer.saveFailure(
          feedId: feed.id,
          error: 'notAnsybl',
          message: 'The feed root no longer holds an Ansybl feed',
        );
        return RefreshResult.failed;
    }
  }
}
