import '../crypto.dart';
import '../v1_0/check.dart' show SignatureStatus;
import 'check.dart';
import 'hash.dart';
import 'signing.dart';

/// One feed a feed list names (ANSYBL-LIST §2.1).
final class FeedListSource {
  const FeedListSource({
    required this.fingerprint,
    required this.feedRoot,
    this.feeds = const ['posts'],
    this.title,
  });

  /// The fingerprint the source's key bundle must have.
  final String fingerprint;

  /// Where the source's feed root is.
  final String feedRoot;

  /// The feed types to include: `posts` unless the list says otherwise.
  final List<String> feeds;

  /// A name the list's publisher chose. The source's own manifest title is
  /// preferred; this one may be shown as a label (ANSYBL-LIST §2.1).
  final String? title;
}

/// The result of checking a feed list against its publisher's key bundle
/// (ANSYBL-LIST §5 step 1).
final class FeedListCheck {
  const FeedListCheck({
    required this.problems,
    required this.sources,
    this.title,
    this.description,
    this.publisher,
    this.fingerprint,
    this.unlisted = false,
  });

  /// Everything wrong. A list with any problem must not be used.
  final List<Problem> problems;

  /// The sources whose entries in the list are well formed, in the
  /// publisher's order.
  final List<FeedListSource> sources;

  final String? title;
  final String? description;

  /// The feed root of the list's publisher, where its key bundle is.
  final String? publisher;

  /// The publisher's fingerprint, as the list gives it.
  final String? fingerprint;

  /// Served at a private address (ANSYBL-LIST §3.2): its address must never
  /// be shown to others, and it must never be called private or secret.
  final bool unlisted;

  bool get ok => problems.isEmpty;
}

/// Checks a feed list (ANSYBL-LIST §2, §5 step 1) against [bundle], the key
/// bundle found at the list's `publisher`: the bundle's signature and
/// fingerprint, the list's fingerprint and publisher, its signature, and
/// that each source is named once by a fingerprint its feed root ends with.
///
/// [where] names the list in problems, such as its path.
Future<FeedListCheck> checkFeedList11(
  Map<String, Object?> list,
  Map<String, Object?> bundle, {
  String where = 'list',
}) async {
  final problems = <Problem>[];
  void fail(ProblemKind kind, String message) =>
      problems.add(Problem(kind, where, message));

  if (list['type'] != 'feed_list') {
    fail(ProblemKind.structure, 'is not a feed_list');
  }
  final title = list['title'];
  if (title is! String || title.isEmpty) {
    fail(ProblemKind.structure, 'has no title');
  }
  final publisher = list['publisher'];
  final fingerprint = list['fingerprint'];
  final unlisted = list['unlisted'] == true;

  final identity = bundle['identity'];
  Ed25519PublicKey? key;
  if (identity is String) {
    try {
      key = Ed25519PublicKey.parse(identity);
    } on MalformedValueException catch (e) {
      fail(ProblemKind.malformed, "publisher's identity: ${e.message}");
    }
  } else {
    fail(ProblemKind.structure, "publisher's key bundle has no identity");
  }

  if (key != null) {
    switch (await verifyObject11(bundle, key)) {
      case SignatureStatus.valid:
        break;
      case SignatureStatus.mismatch:
        fail(
          ProblemKind.signature,
          "publisher's key bundle signature doesn't match",
        );
      case SignatureStatus.malformed:
        fail(
          ProblemKind.malformed,
          "publisher's key bundle signature is malformed",
        );
    }
    if (bundle['fingerprint'] != key.fingerprint ||
        fingerprint != key.fingerprint) {
      fail(ProblemKind.fingerprint, "fingerprint isn't the publisher's");
    }
    switch (await verifyObject11(list, key)) {
      case SignatureStatus.valid:
        break;
      case SignatureStatus.mismatch:
        fail(ProblemKind.signature, "signature doesn't match");
      case SignatureStatus.malformed:
        fail(ProblemKind.malformed, 'signature is missing or malformed');
    }
  }
  if (publisher is! String ||
      fingerprint is! String ||
      !feedRootMatches(publisher, fingerprint)) {
    fail(
      ProblemKind.fingerprint,
      "publisher doesn't end with the fingerprint's hex",
    );
  }

  final sources = <FeedListSource>[];
  final seen = <String>{};
  final rawSources = list['sources'];
  if (rawSources is! List) {
    fail(ProblemKind.structure, 'has no sources list');
  } else {
    for (final (i, s) in rawSources.indexed) {
      if (s is! Map<String, Object?> ||
          s['fingerprint'] is! String ||
          s['feed_root'] is! String) {
        fail(
          ProblemKind.structure,
          'sources[$i] needs a fingerprint and a feed_root',
        );
        continue;
      }
      final fp = s['fingerprint']! as String;
      final root = s['feed_root']! as String;
      if (!seen.add(fp)) {
        fail(ProblemKind.structure, 'sources[$i] names a fingerprint twice');
        continue;
      }
      if (!isHash(fp) || !feedRootMatches(root, fp)) {
        fail(
          ProblemKind.fingerprint,
          "sources[$i] feed_root doesn't end with its fingerprint's hex",
        );
        continue;
      }
      final feeds = s['feeds'];
      sources.add(
        FeedListSource(
          fingerprint: fp,
          feedRoot: root,
          feeds: feeds is List
              ? feeds.whereType<String>().toList()
              : const ['posts'],
          title: s['title'] is String ? s['title']! as String : null,
        ),
      );
    }
  }

  return FeedListCheck(
    problems: problems,
    sources: sources,
    title: title is String ? title : null,
    description: list['description'] is String
        ? list['description']! as String
        : null,
    publisher: publisher is String ? publisher : null,
    fingerprint: fingerprint is String ? fingerprint : null,
    unlisted: unlisted,
  );
}

/// Whether [source]'s feed root, checked as [root], is the identity the
/// list names (ANSYBL-LIST §5 step 2). If not, the host is serving someone
/// else's feed: skip the source and say so.
bool sourceMatches(FeedListSource source, FeedRootCheck root) =>
    root.fingerprint == source.fingerprint &&
    !root.problems.any((p) => p.kind == ProblemKind.fingerprint);
