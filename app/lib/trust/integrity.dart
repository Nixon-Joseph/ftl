import 'dart:convert';

import 'package:ansybl/ansybl.dart' show Problem;

/// A problem with a 1.1 feed as a whole, as stored after a refresh.
typedef FeedProblem = ({String kind, String where, String message});

/// The problems that put a warning on the whole feed (D10): a broken
/// chain, a count going down, a rewrite with no record, a key bundle or
/// manifest that doesn't check out. An item whose own signature fails is
/// labelled on the item instead (D12), so it isn't counted here.
List<FeedProblem> feedProblems(Iterable<FeedProblem> problems) => [
  for (final p in problems)
    if (!(_entryLine.hasMatch(p.where) &&
        (p.kind == 'signature' || p.kind == 'malformed')))
      p,
];

final _entryLine = RegExp(r'/chunk/\d+\.ansybl:\d+$');

List<FeedProblem> problemsOf(Iterable<Problem> problems) => [
  for (final p in problems)
    (kind: p.kind.name, where: p.where, message: p.message),
];

/// The problems stored in `sync_states.problems_json`.
List<FeedProblem> decodeProblems(String json) => [
  for (final p in (jsonDecode(json) as List).cast<Map<String, Object?>>())
    (
      kind: p['kind']! as String,
      where: p['where']! as String,
      message: p['message']! as String,
    ),
];

/// The warning, in plain words (D10): never "deleted" or "hacked", only
/// what FTL found.
String historyWarning(List<FeedProblem> problems) {
  final first = problems.first;
  final more = problems.length - 1;
  return "This feed's history doesn't check out: ${first.message} "
      '(${first.where})${more > 0 ? ', and $more more' : ''}. '
      'FTL keeps what it had and shows nothing new until it does.';
}

/// One of a 1.1 feed's checks, as feed details lists them (F11): what was
/// checked, and the first problem found with it, if any.
typedef Check11 = ({String what, FeedProblem? problem, int more});

/// A 1.1 feed's checks from its last refresh (F11): the key bundle, the
/// manifest, the head, the index, each chunk held (its header, entries'
/// place and seal), and the chain through them. [problems] are all of the
/// last refresh's, including items' own: an item's signature counts under
/// its chunk too.
List<Check11> checks11(
  List<FeedProblem> problems, {
  required int oldestChunk,
  required int newestChunk,
}) {
  const chainKinds = {'chain', 'tip', 'counts', 'regression', 'rewrite'};
  final rows = <String, List<FeedProblem>>{
    'Key bundle': [],
    'Manifest': [],
    'Head': [],
    'Index': [],
    for (var s = oldestChunk; s <= newestChunk; s++)
      'Chunk $s${s == newestChunk ? ' (open)' : ''}': [],
    'Chain': [],
  };
  String rowOf(FeedProblem p) {
    if (chainKinds.contains(p.kind)) return 'Chain';
    final where = p.where;
    if (where.startsWith('keys.ansybl') ||
        where == 'feed root' ||
        p.kind == 'fingerprint') {
      return 'Key bundle';
    }
    if (where.startsWith('feed.ansybl')) return 'Manifest';
    if (where.startsWith('posts/head.ansybl')) return 'Head';
    if (where.startsWith('posts/index.ansybl')) return 'Index';
    final chunk = RegExp(r'^posts/chunk/(\d+)\.ansybl').firstMatch(where);
    if (chunk != null) {
      final seq = int.parse(chunk[1]!);
      final key = rows.keys.firstWhere(
        (k) => k == 'Chunk $seq' || k == 'Chunk $seq (open)',
        orElse: () => 'Chain',
      );
      return key;
    }
    return 'Key bundle';
  }

  for (final p in problems) {
    rows[rowOf(p)]!.add(p);
  }
  return [
    for (final MapEntry(key: what, value: found) in rows.entries)
      (
        what: what,
        problem: found.firstOrNull,
        more: found.isEmpty ? 0 : found.length - 1,
      ),
  ];
}
