import 'dart:convert';

import 'detect.dart';
import 'model/feed.dart';
import 'v1_0/parser.dart';

/// The outcome of reading a feed document: always one of three, never an
/// exception, so one bad feed can't affect any other (D9, F6).
sealed class ReadResult {
  const ReadResult(this.version);

  final VersionInfo version;
}

/// The feed was read. With [VersionInfo.support] `partial` it's a newer 1.x:
/// show the banner, and report failed checks as "couldn't be checked" (D9).
final class FeedRead extends ReadResult {
  const FeedRead(super.version, this.feed);

  final Feed feed;
}

/// A version or layout this FTL can't read yet: a new major version, or 1.1
/// before Phase 5. Try again after FTL updates (F6).
final class FeedNotSupported extends ReadResult {
  const FeedNotSupported(super.version);
}

/// Not a feed FTL can read: not JSON, not Ansybl, or missing what every
/// feed needs (F4).
final class FeedUnreadable extends ReadResult {
  const FeedUnreadable(super.version, this.reason);

  final String reason;
}

const _unknown = VersionInfo(
  shape: DocumentShape.unknown,
  support: Support.none,
);

/// Reads a feed document from its text.
ReadResult readFeedDocument(String text) {
  final Object? document;
  try {
    document = jsonDecode(text);
  } on FormatException {
    return const FeedUnreadable(_unknown, 'The document is not valid JSON');
  }

  final version = detectVersion(document);
  switch (version) {
    case VersionInfo(shape: DocumentShape.unknown):
      return FeedUnreadable(version, 'The document is not an Ansybl feed');
    case VersionInfo(support: Support.none):
      return FeedNotSupported(version);
    default:
      try {
        return FeedRead(version, parseFeed10(document));
      } on UnreadableFeedException catch (e) {
        return FeedUnreadable(version, e.message);
      }
  }
}
