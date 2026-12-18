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
