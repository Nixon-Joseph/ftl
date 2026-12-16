import '../crypto.dart';
import '../detect.dart';
import 'item.dart';

/// A place where a feed doesn't follow the format exactly (F4).
///
/// Notes never stop a feed from being read; they are listed in its details.
final class SchemaNote {
  const SchemaNote(this.path, this.message);

  /// Where in the document, such as `items[3].title`; empty for the document.
  final String path;

  /// What's wrong, in plain words: "is longer than 200 characters".
  final String message;

  @override
  bool operator ==(Object other) =>
      other is SchemaNote && other.path == path && other.message == message;

  @override
  int get hashCode => Object.hash(path, message);

  @override
  String toString() => path.isEmpty ? message : '$path $message';
}

/// A feed's or item's author.
final class Author {
  const Author({
    required this.name,
    this.publicKeyText,
    this.publicKey,
    this.url,
    this.avatar,
    this.extensions = const {},
  });

  /// The name as written, or empty if the author has none.
  final String name;

  /// `public_key` exactly as written, if present.
  final String? publicKeyText;

  /// The key, or `null` if it's missing or malformed.
  final Ed25519PublicKey? publicKey;

  final String? url;

  /// Not covered by any signature (F7).
  final String? avatar;

  /// Extension fields (`_name`), kept as they are.
  final Map<String, Object?> extensions;
}

/// An Ansybl 1.0 feed, read leniently.
///
/// Its title, icon and description are not covered by any signature: the 1.0
/// feed-level signature can't be checked and is ignored (F4).
final class Feed {
  const Feed({
    required this.version,
    required this.title,
    required this.author,
    required this.items,
    this.homePageUrl,
    this.feedUrl,
    this.description,
    this.icon,
    this.language,
    this.extensions = const {},
    this.notes = const [],
  });

  /// The version the document declares, if it declares one FTL recognises.
  final AnsyblVersion? version;

  /// The title as written, or empty if the feed has none.
  final String title;

  final String? homePageUrl;
  final String? feedUrl;
  final String? description;
  final String? icon;
  final String? language;
  final Author author;

  /// Items in document order (newest first in 1.0).
  final List<Item> items;

  /// Extension fields (`_name`), kept as they are.
  final Map<String, Object?> extensions;

  /// Everywhere the document doesn't follow the format exactly.
  final List<SchemaNote> notes;
}
