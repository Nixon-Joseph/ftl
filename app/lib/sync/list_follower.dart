import 'dart:convert';

import 'package:ansybl/ansybl.dart' hide Feed;
import 'package:drift/drift.dart';

import '../data/database.dart';
import '../data/feed_store.dart';
import '../data/feed_writer.dart';
import '../data/subscribed_list.dart';
import 'loader.dart';

/// What following one source of a list came to (D42).
enum SourceResult {
  /// Followed now.
  followed,

  /// Already followed: left as it is.
  alreadyFollowed,

  /// Its feed root serves another identity than the list names: skipped
  /// (ANSYBL-LIST §5 step 2).
  notTheSource,

  /// Couldn't be fetched or read: tried again at the list's next refresh.
  unreadable,
}

/// Subscribing to feed lists, and following their sources one by one
/// (D42, ANSYBL-LIST §5).
final class ListFollower {
  ListFollower({
    required AppDatabase db,
    required this._loader,
    DateTime Function()? clock,
  }) : _db = db,
       _clock = clock ?? DateTime.now,
       _writer = FeedWriter(db, clock: clock);

  final AppDatabase _db;
  final FeedLoader _loader;
  final FeedWriter _writer;
  final DateTime Function() _clock;

  /// How often a subscribed list is read again, at least (D42).
  static const refreshEvery = Duration(hours: 24);

  /// Follows [source] on its own, as from a list opened as a directory:
  /// only if its feed root is the identity the list names. With [listId],
  /// as part of that subscribed list.
  Future<SourceResult> followSource(
    FeedListSource source, {
    int? listId,
  }) async {
    final root = source.feedRoot.endsWith('/')
        ? source.feedRoot.substring(0, source.feedRoot.length - 1)
        : source.feedRoot;
    final store = FeedStore(_db);
    final known =
        await store.findByUrl([Uri.parse('$root/feed.ansybl')]) ??
        await store.findByFingerprint(source.fingerprint);
    if (known != null && known.followed) return SourceResult.alreadyFollowed;
    final read = await _loader.follow11(Uri.parse(root));
    if (read is! SyncChecked || read.state.identity.isEmpty) {
      return SourceResult.unreadable;
    }
    if (read.state.fingerprint != source.fingerprint) {
      return SourceResult.notTheSource;
    }
    final id = await _writer.saveRead11(feedId: known?.id, read: read);
    if (listId != null) {
      await (_db.update(_db.feeds)..where((f) => f.id.equals(id))).write(
        FeedsCompanion(listId: Value(listId)),
      );
    }
    return SourceResult.followed;
  }

  /// Subscribes to the list [read] (D42): stores it and follows every
  /// source it names. Returns the list's id.
  Future<int> subscribe(ListRead read) async {
    final check = read.check;
    final fields = FeedListsCompanion(
      url: Value('${read.url}'),
      title: Value(check.title ?? ''),
      description: Value(check.description),
      publisher: Value(check.publisher),
      fingerprint: Value(check.fingerprint),
      unlisted: Value(check.unlisted),
    );
    // Subscribed already: the same row, so its feeds stay its own.
    final existing = await (_db.select(
      _db.feedLists,
    )..where((l) => l.url.equals('${read.url}'))).getSingleOrNull();
    final int id;
    if (existing == null) {
      id = await _db
          .into(_db.feedLists)
          .insert(fields.copyWith(addedAt: Value(_clock())));
    } else {
      id = existing.id;
      await (_db.update(
        _db.feedLists,
      )..where((l) => l.id.equals(id))).write(fields);
    }
    await _keepInStep(id, check);
    return id;
  }

  /// Reads every subscribed list not read for a day, and keeps its feeds in
  /// step (D42). A list that can't be read or doesn't check out changes
  /// nothing. With [only], just that list; with [force], also if it was read
  /// within the day.
  Future<void> refreshLists({bool force = false, int? only}) async {
    final now = _clock();
    for (final list in await _db.select(_db.feedLists).get()) {
      if (only != null && list.id != only) continue;
      final last = list.lastFetchAt;
      if (!force && last != null && now.difference(last) < refreshEvery) {
        continue;
      }
      final read = await _loader.readList11(Uri.parse(list.url));
      // No connection isn't the list's fault (D40): tried again next time.
      if (read.failure?.error == FetchError.network) continue;
      if (read.failure != null || !read.check.ok) {
        await (_db.update(
          _db.feedLists,
        )..where((l) => l.id.equals(list.id))).write(
          FeedListsCompanion(
            lastFetchAt: Value(now),
            problemsJson: Value(
              jsonEncode([
                if (read.failure case final f?)
                  {'kind': 'missing', 'where': 'list', 'message': f.message},
                for (final p in read.check.problems)
                  {'kind': p.kind.name, 'where': p.where, 'message': p.message},
              ]),
            ),
          ),
        );
        continue;
      }
      await (_db.update(
        _db.feedLists,
      )..where((l) => l.id.equals(list.id))).write(
        FeedListsCompanion(
          title: Value(read.check.title ?? list.title),
          description: Value(read.check.description),
        ),
      );
      await _keepInStep(list.id, read.check);
    }
  }

  /// Unsubscribes from a list: the feeds followed through it are
  /// unfollowed (their starred items kept, D14); feeds the person followed
  /// themselves stay.
  Future<void> unsubscribe(int listId) async {
    final through = await (_db.select(
      _db.feeds,
    )..where((f) => f.listId.equals(listId))).get();
    for (final feed in through) {
      await _letGo(feed, listId);
    }
    await (_db.delete(_db.feedLists)..where((l) => l.id.equals(listId))).go();
  }

  /// Unfollows [feed], which the list [listId] no longer brings, unless
  /// another subscribed list names it: then it's followed through that one.
  Future<void> _letGo(Feed feed, int listId) async {
    for (final other in await _db.select(_db.feedLists).get()) {
      if (other.id == listId || !feedInList(feed, other)) continue;
      await (_db.update(_db.feeds)..where((f) => f.id.equals(feed.id))).write(
        FeedsCompanion(listId: Value(other.id)),
      );
      return;
    }
    await FeedStore(_db).unfollow(feed.id);
  }

  /// Keeps one feed followed through a list when the list lets it go.
  Future<void> keepFollowing(int feedId) =>
      (_db.update(_db.feeds)..where((f) => f.id.equals(feedId))).write(
        const FeedsCompanion(listId: Value(null)),
      );

  /// Follows the list's sources not followed yet, and unfollows the feeds
  /// followed through it that it no longer names.
  Future<void> _keepInStep(int listId, FeedListCheck check) async {
    final problems = <Map<String, String>>[];
    for (final source in check.sources) {
      final result = await followSource(source, listId: listId);
      switch (result) {
        case SourceResult.notTheSource:
          problems.add({
            'kind': 'fingerprint',
            'where': source.feedRoot,
            'message':
                "serves another identity than the list names, so it's skipped",
          });
        case SourceResult.unreadable:
          problems.add({
            'kind': 'missing',
            'where': source.feedRoot,
            'message':
                "couldn't be read; tried again at the list's next refresh",
          });
        case SourceResult.followed || SourceResult.alreadyFollowed:
          break;
      }
    }
    final named = {for (final s in check.sources) _hexOf(s.feedRoot)};
    final through = await (_db.select(
      _db.feeds,
    )..where((f) => f.listId.equals(listId))).get();
    for (final feed in through) {
      final hex = _hexOf(feed.url.replaceFirst(RegExp(r'/feed\.ansybl$'), ''));
      if (!named.contains(hex)) await _letGo(feed, listId);
    }
    await (_db.update(_db.feedLists)..where((l) => l.id.equals(listId))).write(
      FeedListsCompanion(
        lastFetchAt: Value(_clock()),
        sourcesJson: Value(
          jsonEncode([
            for (final s in check.sources)
              {
                'fingerprint': s.fingerprint,
                'feed_root': s.feedRoot,
                'title': ?s.title,
              },
          ]),
        ),
        problemsJson: Value(jsonEncode(problems)),
      ),
    );
  }

  /// A feed root's last segment: its identity's fingerprint in hex
  /// (ANSYBL-CORE §5.1).
  static String _hexOf(String feedRoot) =>
      Uri.parse(feedRoot).pathSegments.where((s) => s.isNotEmpty).lastOrNull ??
      '';
}
