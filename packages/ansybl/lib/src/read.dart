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

/// A version or layout this FTL can't read yet, such as a new major
/// version. Try again after FTL updates (F6).
final class FeedNotSupported extends ReadResult {
  const FeedNotSupported(super.version);
}

/// A 1.1 manifest: the feed is the feed root it names, read and checked
/// with `FeedReader11` (ANSYBL-CHUNK §10.1), not from this one document.
final class FeedIsRoot11 extends ReadResult {
  const FeedIsRoot11(super.version);
}

/// A 1.1 feed list: sources to follow, checked with `FeedReader11.readList`
/// (ANSYBL-LIST §5), not a feed.
final class FeedIsList extends ReadResult {
  const FeedIsList(super.version);
}

/// Why a document is [FeedUnreadable], so the app can say it plainly (F1).
enum UnreadableKind {
  /// An HTML page: "This is a web page, not an Ansybl feed." (F1)
  webPage,

  /// Not JSON at all (and not a web page), such as an RSS feed.
  notJson,

  /// JSON, but not an Ansybl document.
  notAnsybl,

  /// An Ansybl 1.0 document missing what every feed needs (F4).
  missingRequired,
}

/// Not a feed FTL can read: not JSON, not Ansybl, or missing what every
/// feed needs (F4).
final class FeedUnreadable extends ReadResult {
  const FeedUnreadable(super.version, this.kind, this.reason);

  final UnreadableKind kind;

  /// Details in plain words.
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
    return _looksLikeHtml(text)
        ? const FeedUnreadable(
            _unknown,
            UnreadableKind.webPage,
            'This is a web page, not an Ansybl feed',
          )
        : const FeedUnreadable(
            _unknown,
            UnreadableKind.notJson,
            'The document is not valid JSON',
          );
  }

  final version = detectVersion(document);
  switch (version) {
    case VersionInfo(shape: DocumentShape.unknown):
      return FeedUnreadable(
        version,
        UnreadableKind.notAnsybl,
        'The document is not an Ansybl feed',
      );
    case VersionInfo(support: Support.none):
      return FeedNotSupported(version);
    case VersionInfo(shape: DocumentShape.manifest):
      return FeedIsRoot11(version);
    case VersionInfo(shape: DocumentShape.list):
      return FeedIsList(version);
    default:
      try {
        return FeedRead(version, parseFeed10(document));
      } on UnreadableFeedException catch (e) {
        return FeedUnreadable(
          version,
          UnreadableKind.missingRequired,
          e.message,
        );
      }
  }
}

final _html = RegExp(
  r'^\s*(<!--.*?-->\s*)*<(!doctype\s+html|html|head|body)[\s>]',
  caseSensitive: false,
  dotAll: true,
);

/// An HTML page rather than some other non-JSON text (an RSS feed, say).
bool _looksLikeHtml(String text) =>
    _html.hasMatch(text.length > 4096 ? text.substring(0, 4096) : text);
