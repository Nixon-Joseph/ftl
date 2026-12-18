import 'check.dart';

/// A move to a new host keeps the identity; a rotation moves to a new one
/// (ANSYBL-CORE §9).
enum MoveKind { move, rotation }

/// What FTL makes of a feed's announced move (ANSYBL-CORE §9).
final class MoveDecision {
  const MoveDecision({
    required this.kind,
    required this.to,
    required this.follow,
    this.reason,
  });

  final MoveKind kind;

  /// The new manifest's URL.
  final String to;

  /// Whether to follow: start reading the new feed root in the old one's
  /// place. A rotation that is followed must still be shown to the person
  /// (ANSYBL-PM §2.6).
  final bool follow;

  /// Why not, when [follow] is false.
  final String? reason;
}

/// The feed root a manifest URL belongs to: the URL without its last
/// segment, `feed.ansybl` (ANSYBL-CORE §5.1).
Uri feedRootOfManifest(String manifestUrl) {
  final uri = Uri.parse(manifestUrl);
  final segments = [...uri.pathSegments];
  if (segments.isNotEmpty && segments.last == 'feed.ansybl') {
    segments.removeLast();
  }
  return uri.replace(pathSegments: segments);
}

/// Decides whether to follow [from]'s move to the feed root checked as
/// [to] (ANSYBL-CORE §9, ANSYBL-PM §2.6).
///
/// FTL follows a move only when the new root's key bundle and manifest
/// check out, and either the identity is the same (a move) or the old key
/// bundle names the new fingerprint in `superseded_by` and the new bundle
/// names the old one in `rotated_from` (a rotation). Anything else could be
/// someone taking over the feed, so it isn't followed.
MoveDecision resolveMove(FeedRootCheck from, FeedRootCheck to) {
  final target = from.movedTo!;
  final fromPrint = from.fingerprint;
  final toPrint = to.fingerprint;
  final kind = fromPrint != null && fromPrint == toPrint
      ? MoveKind.move
      : MoveKind.rotation;

  MoveDecision no(String reason) =>
      MoveDecision(kind: kind, to: target, follow: false, reason: reason);

  if (fromPrint == null) return no("The old feed's key isn't readable");
  if (toPrint == null) return no("The new feed's key isn't readable");
  const identityProblems = {
    ProblemKind.missing,
    ProblemKind.malformed,
    ProblemKind.signature,
    ProblemKind.fingerprint,
  };
  final rootProblems = to.problems.where(
    (p) =>
        identityProblems.contains(p.kind) &&
        (p.where == 'keys.ansybl' ||
            p.where == 'feed.ansybl' ||
            p.where == 'feed root'),
  );
  if (rootProblems.isNotEmpty) {
    return no("The new feed's key bundle or manifest doesn't check out");
  }
  if (kind == MoveKind.move) {
    return MoveDecision(kind: kind, to: target, follow: true);
  }
  if (from.bundle?['superseded_by'] != toPrint) {
    return no("The old key bundle doesn't name the new identity");
  }
  if (to.bundle?['rotated_from'] != fromPrint) {
    return no("The new key bundle doesn't name the old identity");
  }
  return MoveDecision(kind: kind, to: target, follow: true);
}
