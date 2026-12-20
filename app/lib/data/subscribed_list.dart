import 'dart:convert';

import 'database.dart';
import 'feed_store.dart';

/// A row of the home screen: a feed, or a subscribed list shown as one feed
/// (F2, D43).
abstract interface class HomeEntry {
  String get displayTitle;
  DateTime? get lastChangeAt;
  int get unread;
}

/// One source a subscribed list names.
typedef ListSource = ({String fingerprint, String feedRoot, String? title});

/// The sources [list] named when it was last read.
List<ListSource> sourcesOf(FeedList list) => [
  for (final s in (jsonDecode(list.sourcesJson) as List).cast<Map>())
    (
      fingerprint: '${s['fingerprint']}',
      feedRoot: '${s['feed_root']}',
      title: s['title'] as String?,
    ),
];

final _root11 = RegExp(r'/([0-9a-f]{64})/feed\.ansybl$');

/// Whether [feed] belongs to [list]: followed through it, or named by it
/// and followed some other way (by the person, or through another list). A
/// 1.1 feed root's last segment is its identity's fingerprint (CORE §5.1).
bool feedInList(Feed feed, FeedList list) {
  if (!feed.followed) return false;
  if (feed.listId == list.id) return true;
  final hex = _root11.firstMatch(feed.url)?[1];
  return hex != null && sourcesOf(list).any((s) => s.fingerprint == 'b3:$hex');
}

/// A subscribed list as the app shows it: one feed, made of the feeds it
/// names (D43).
final class SubscribedList implements HomeEntry {
  SubscribedList(this.list, Iterable<FeedListEntry> followed)
    : feeds = [
        for (final f in followed)
          if (feedInList(f.feed, list)) f,
      ];

  final FeedList list;

  /// The followed feeds it's made of.
  final List<FeedListEntry> feeds;

  List<int> get feedIds => [for (final f in feeds) f.feed.id]..sort();

  @override
  String get displayTitle =>
      list.title.trim().isEmpty ? 'Feed list' : list.title.trim();

  @override
  int get unread => feeds.fold(0, (n, f) => n + f.unread);

  @override
  DateTime? get lastChangeAt => feeds
      .map((f) => f.lastChangeAt)
      .nonNulls
      .fold(null, (a, b) => a == null || b.isAfter(a) ? b : a);

  /// What went wrong last time, with the list or one of its sources.
  late final List<({String kind, String where, String message})> problems = [
    for (final p in (jsonDecode(list.problemsJson) as List).cast<Map>())
      (
        kind: '${p['kind']}',
        where: '${p['where']}',
        message: '${p['message']}',
      ),
  ];

  /// Whether its row has a warning mark: one of its feeds has a warning, or
  /// the list or a source doesn't check out. A source that can't be reached
  /// is only told in the list's details.
  bool hasWarning(DateTime now) =>
      problems.any((p) => p.kind != 'missing') ||
      feeds.any((f) => f.warnings(now).isNotEmpty);
}

/// The home screen's rows: each subscribed list as one, and the feeds that
/// aren't followed only through a list.
List<HomeEntry> homeEntries(
  List<FeedListEntry> feeds,
  List<FeedList> lists,
  FeedSort sort,
) {
  final ids = {for (final l in lists) l.id};
  final rows = <HomeEntry>[
    for (final l in lists) SubscribedList(l, feeds),
    for (final f in feeds)
      if (!ids.contains(f.feed.listId)) f,
  ];
  int byTitle(HomeEntry a, HomeEntry b) =>
      a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase());
  int byNewest(HomeEntry a, HomeEntry b) {
    final x = a.lastChangeAt, y = b.lastChangeAt;
    if (x == null || y == null) {
      return x == y ? byTitle(a, b) : (x == null ? 1 : -1);
    }
    final order = y.compareTo(x);
    return order != 0 ? order : byTitle(a, b);
  }

  return rows..sort(sort == FeedSort.title ? byTitle : byNewest);
}
