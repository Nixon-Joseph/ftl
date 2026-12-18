import 'feed.dart';

/// One item of a feed.
///
/// Fields keep the text as written. [raw] is the item exactly as decoded, so
/// a later FTL can read and check stored items again.
final class Item {
  const Item({
    required this.id,
    required this.raw,
    this.guid,
    this.uuid,
    this.url,
    this.title,
    this.summary,
    this.contentText,
    this.contentHtml,
    this.contentMarkdown,
    this.datePublished,
    this.published,
    this.dateModified,
    this.modified,
    this.author,
    this.tags = const [],
    this.attachments = const [],
    this.inReplyTo,
    this.interactions,
    this.signatureText,
    this.extensions = const {},
  });

  /// The item's identity: items are matched by it across refreshes (F4).
  final String id;

  /// In a 1.1 feed, the item's place in the chain: what redactions name and
  /// the index sorts by (ANSYBL-CORE §3.4). [id] stays its public
  /// identifier. `null` in a 1.0 feed.
  final String? guid;

  /// Not covered by a 1.0 signature. In 1.1 every member is signed
  /// (ANSYBL-CORE §7.2).
  final String? uuid;
  final String? url;
  final String? title;
  final String? summary;
  final String? contentText;
  final String? contentHtml;
  final String? contentMarkdown;

  /// `date_published` as written.
  final String? datePublished;

  /// [datePublished] as a time, if it's a valid ISO 8601 date.
  final DateTime? published;

  /// `date_modified` as written. Not covered by the signature.
  final String? dateModified;
  final DateTime? modified;

  /// The item's own author, overriding the feed's. When present, its key is
  /// the one the item is checked against.
  final Author? author;

  /// Not covered by the signature.
  final List<String> tags;
  final List<Attachment> attachments;
  final String? inReplyTo;

  /// Not covered by the signature.
  final Interactions? interactions;

  /// `signature` exactly as written, if present.
  final String? signatureText;

  /// Extension fields (`_name`), kept as they are. Not covered by the
  /// signature.
  final Map<String, Object?> extensions;

  /// The item as decoded from the document.
  final Map<String, Object?> raw;
}

/// A file attached to an item.
///
/// Only [url], [mimeType], [sizeInBytes] and [altText] are covered by the
/// item's signature. [dataUri] must never be shown as the attachment (F7).
final class Attachment {
  const Attachment({
    this.url,
    this.mimeType,
    this.title,
    this.sizeInBytes,
    this.durationInSeconds,
    this.width,
    this.height,
    this.altText,
    this.blurhash,
    this.dataUri,
    this.extensions = const {},
  });

  final String? url;
  final String? mimeType;
  final String? title;
  final int? sizeInBytes;
  final num? durationInSeconds;
  final int? width;
  final int? height;
  final String? altText;
  final String? blurhash;
  final String? dataUri;
  final Map<String, Object?> extensions;
}

/// Counts and links for replies, likes and shares. Not covered by the
/// signature; readers can't post anything through them.
final class Interactions {
  const Interactions({
    this.repliesCount,
    this.likesCount,
    this.sharesCount,
    this.repliesUrl,
    this.likesUrl,
    this.sharesUrl,
    this.extensions = const {},
  });

  final int? repliesCount;
  final int? likesCount;
  final int? sharesCount;
  final String? repliesUrl;
  final String? likesUrl;
  final String? sharesUrl;
  final Map<String, Object?> extensions;
}
