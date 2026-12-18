import '../crypto.dart';
import '../detect.dart';
import '../model/feed.dart';
import '../model/item.dart';

/// A 1.0 feed document that can't be read at all.
///
/// Only a document that isn't a JSON object, a missing `items` array or a
/// missing `author.public_key` makes a feed unreadable (F4).
class UnreadableFeedException implements Exception {
  const UnreadableFeedException(this.message);

  final String message;

  @override
  String toString() => 'UnreadableFeedException: $message';
}

/// Reads a decoded 1.0 feed document leniently (F4).
///
/// Everything that can be read safely is read; each place where the document
/// doesn't follow the format exactly becomes a [SchemaNote]. Items without an
/// `id`, and repeats of an `id`, are left out with a note. Extension fields
/// (`_name`) are kept and never noted. The feed-level `signature` is ignored.
///
/// Throws [UnreadableFeedException] when the feed can't be read at all.
Feed parseFeed10(Object? document) {
  if (document is! Map<String, Object?>) {
    throw const UnreadableFeedException('The document is not a JSON object');
  }
  final r = _Reader();

  final versionText = document['version'];
  AnsyblVersion? version;
  if (versionText == null) {
    r.note('version', 'is missing');
  } else if (versionText is! String) {
    r.note('version', 'should be text');
  } else {
    version = AnsyblVersion.tryParse(versionText);
    if (version == null) {
      r.note('version', 'is not a version FTL recognises: "$versionText"');
    } else if (versionText != version.uri) {
      r.note('version', 'should be written ${version.uri}');
    }
  }

  final rawItems = document['items'];
  if (rawItems is! List) {
    throw const UnreadableFeedException('The feed has no "items" list');
  }

  final rawAuthor = document['author'];
  if (rawAuthor is! Map<String, Object?>) {
    throw const UnreadableFeedException('The feed has no author');
  }
  if (rawAuthor['public_key'] is! String) {
    throw const UnreadableFeedException("The feed's author has no public key");
  }
  final author = r.author(rawAuthor, 'author')!;

  r.unknownFields(document, '', _feedFields);

  final items = <Item>[];
  final seenIds = <String>{};
  for (var i = 0; i < rawItems.length; i++) {
    final item = r.item(rawItems[i], 'items[$i]');
    if (item == null) continue;
    if (!seenIds.add(item.id)) {
      r.note('items[$i]', 'repeats the id "${item.id}" and is left out');
      continue;
    }
    items.add(item);
  }

  final language = r.string(document, 'language', '');
  if (language != null && !_language.hasMatch(language)) {
    r.note('language', 'should look like "en" or "en-US"');
  }

  return Feed(
    version: version,
    title:
        r.string(document, 'title', '', required: true, maxLength: 200) ?? '',
    homePageUrl: r.url(document, 'home_page_url', '', required: true),
    feedUrl: r.url(document, 'feed_url', '', required: true),
    description: r.string(document, 'description', '', maxLength: 500),
    icon: r.url(document, 'icon', ''),
    language: language,
    author: author,
    items: items,
    extensions: _extensions(document),
    notes: r.notes,
  );
}

const _feedFields = {
  'version',
  'title',
  'home_page_url',
  'feed_url',
  'description',
  'icon',
  'language',
  'author',
  'items',
  'signature',
};
const _authorFields = {'name', 'public_key', 'url', 'avatar'};
const _itemFields = {
  'id',
  'uuid',
  'url',
  'title',
  'summary',
  'content_text',
  'content_html',
  'content_markdown',
  'date_published',
  'date_modified',
  'author',
  'tags',
  'attachments',
  'in_reply_to',
  'interactions',
  'signature',
};

/// A 1.1 content item: a 1.0 item with `guid` and `prev`, and `restricted`
/// on a preview (ANSYBL-CORE §7.2).
const _itemFields11 = {..._itemFields, 'guid', 'prev', 'restricted'};
const _attachmentFields = {
  'url',
  'mime_type',
  'title',
  'size_in_bytes',
  'duration_in_seconds',
  'width',
  'height',
  'alt_text',
  'blurhash',
  'data_uri',
};
const _interactionFields = {
  'replies_count',
  'likes_count',
  'shares_count',
  'replies_url',
  'likes_url',
  'shares_url',
};

final _language = RegExp(r'^[a-z]{2}(-[A-Z]{2})?$');
final _tag = RegExp(r'^[a-zA-Z0-9_-]{1,50}$');

Map<String, Object?> _extensions(Map<String, Object?> object) => {
  for (final MapEntry(:key, :value) in object.entries)
    if (key.startsWith('_')) key: value,
};

String _join(String path, String key) => path.isEmpty ? key : '$path.$key';

/// Reads fields and collects notes.
final class _Reader {
  final notes = <SchemaNote>[];

  void note(String path, String message) =>
      notes.add(SchemaNote(path, message));

  void unknownFields(
    Map<String, Object?> object,
    String path,
    Set<String> known,
  ) {
    for (final key in object.keys) {
      if (!key.startsWith('_') && !known.contains(key)) {
        note(_join(path, key), "isn't part of the format");
      }
    }
  }

  String? string(
    Map<String, Object?> object,
    String key,
    String path, {
    bool required = false,
    int? maxLength,
  }) {
    final p = _join(path, key);
    if (!object.containsKey(key)) {
      if (required) note(p, 'is missing');
      return null;
    }
    final value = object[key];
    if (value is! String) {
      note(p, 'should be text');
      return null;
    }
    if (maxLength != null && value.length > maxLength) {
      note(p, 'is longer than $maxLength characters');
    }
    return value;
  }

  String? url(
    Map<String, Object?> object,
    String key,
    String path, {
    bool required = false,
  }) {
    final value = string(object, key, path, required: required);
    if (value != null) {
      final uri = Uri.tryParse(value);
      if (uri == null || !uri.isScheme('https') || uri.host.isEmpty) {
        note(_join(path, key), 'should be an https:// address');
      }
    }
    return value;
  }

  int? integer(
    Map<String, Object?> object,
    String key,
    String path, {
    bool required = false,
  }) {
    final p = _join(path, key);
    if (!object.containsKey(key)) {
      if (required) note(p, 'is missing');
      return null;
    }
    final value = object[key];
    final asInt = switch (value) {
      int i => i,
      double d when d == d.roundToDouble() && d.isFinite => d.toInt(),
      _ => null,
    };
    if (asInt == null || asInt < 0) {
      note(p, 'should be a whole number, 0 or more');
      return null;
    }
    return asInt;
  }

  DateTime? date(String? text, String path) {
    if (text == null) return null;
    final parsed = DateTime.tryParse(text);
    if (parsed == null) note(path, 'is not a valid date');
    return parsed;
  }

  Author? author(
    Map<String, Object?> object,
    String path, {
    bool keyRequired = true,
  }) {
    unknownFields(object, path, _authorFields);
    final keyText = string(object, 'public_key', path, required: keyRequired);
    Ed25519PublicKey? key;
    if (keyText != null) {
      try {
        key = Ed25519PublicKey.parse(keyText);
      } on MalformedValueException catch (e) {
        note(_join(path, 'public_key'), 'is not a valid key: ${e.message}');
      }
    }
    return Author(
      name: string(object, 'name', path, required: true, maxLength: 100) ?? '',
      publicKeyText: keyText,
      publicKey: key,
      url: url(object, 'url', path),
      avatar: url(object, 'avatar', path),
      extensions: _extensions(object),
    );
  }

  Item? item(Object? value, String path, {bool v11 = false}) {
    if (value is! Map<String, Object?>) {
      note(path, "isn't an object and is left out");
      return null;
    }
    final id = value['id'];
    if (id is! String || id.isEmpty) {
      note(path, 'has no id and is left out');
      return null;
    }
    final idUri = Uri.tryParse(id);
    if (idUri == null || !idUri.isScheme('https')) {
      note(_join(path, 'id'), 'should be an https:// address');
    }
    unknownFields(value, path, v11 ? _itemFields11 : _itemFields);

    final contentText = string(value, 'content_text', path);
    final contentHtml = string(value, 'content_html', path);
    final contentMarkdown = string(value, 'content_markdown', path);
    if ([
      contentText,
      contentHtml,
      contentMarkdown,
    ].every((c) => c == null || c.isEmpty)) {
      note(path, 'has no content');
    }

    final datePublished = string(value, 'date_published', path, required: true);
    final dateModified = string(value, 'date_modified', path);

    Author? author;
    if (value.containsKey('author')) {
      final rawAuthor = value['author'];
      if (rawAuthor is Map<String, Object?>) {
        // In 1.1 the author is display information only; its key, if
        // any, is ignored (ANSYBL-CORE §7.2).
        author = this.author(
          rawAuthor,
          _join(path, 'author'),
          keyRequired: !v11,
        );
      } else {
        note(_join(path, 'author'), 'should be an object');
      }
    }

    if (!value.containsKey('signature')) note(path, 'has no signature');

    return Item(
      id: id,
      raw: value,
      guid: v11 ? value['guid'] as String? : null,
      uuid: string(value, 'uuid', path),
      url: url(value, 'url', path, required: true),
      title: string(value, 'title', path, maxLength: 200),
      summary: string(value, 'summary', path, maxLength: 300),
      contentText: contentText,
      contentHtml: contentHtml,
      contentMarkdown: contentMarkdown,
      datePublished: datePublished,
      published: date(datePublished, _join(path, 'date_published')),
      dateModified: dateModified,
      modified: date(dateModified, _join(path, 'date_modified')),
      author: author,
      tags: tags(value, path),
      attachments: attachments(value, path),
      inReplyTo: url(value, 'in_reply_to', path),
      interactions: interactions(value, path),
      signatureText: value.containsKey('signature')
          ? string(value, 'signature', path)
          : null,
      extensions: _extensions(value),
    );
  }

  List<String> tags(Map<String, Object?> item, String path) {
    if (!item.containsKey('tags')) return const [];
    final p = _join(path, 'tags');
    final value = item['tags'];
    if (value is! List) {
      note(p, 'should be a list');
      return const [];
    }
    if (value.length > 20) note(p, 'has more than 20 tags');
    final tags = <String>[];
    for (var i = 0; i < value.length; i++) {
      final tag = value[i];
      if (tag is! String) {
        note('$p[$i]', 'should be text');
        continue;
      }
      if (!_tag.hasMatch(tag)) {
        note('$p[$i]', 'should be up to 50 letters, digits, "-" or "_"');
      }
      tags.add(tag);
    }
    return tags;
  }

  List<Attachment> attachments(Map<String, Object?> item, String path) {
    if (!item.containsKey('attachments')) return const [];
    final p = _join(path, 'attachments');
    final value = item['attachments'];
    if (value is! List) {
      note(p, 'should be a list');
      return const [];
    }
    final result = <Attachment>[];
    for (var i = 0; i < value.length; i++) {
      final a = value[i];
      final ap = '$p[$i]';
      if (a is! Map<String, Object?>) {
        note(ap, "isn't an object and is left out");
        continue;
      }
      unknownFields(a, ap, _attachmentFields);
      final dataUri = string(a, 'data_uri', ap);
      if (dataUri != null && !dataUri.startsWith('data:')) {
        note(_join(ap, 'data_uri'), 'should start with "data:"');
      }
      result.add(
        Attachment(
          url: url(a, 'url', ap, required: true),
          mimeType: string(a, 'mime_type', ap, required: true),
          title: string(a, 'title', ap, maxLength: 100),
          sizeInBytes: integer(a, 'size_in_bytes', ap),
          durationInSeconds: _number(a, 'duration_in_seconds', ap),
          width: integer(a, 'width', ap),
          height: integer(a, 'height', ap),
          altText: string(a, 'alt_text', ap, maxLength: 200),
          blurhash: string(a, 'blurhash', ap),
          dataUri: dataUri,
          extensions: _extensions(a),
        ),
      );
    }
    return result;
  }

  num? _number(Map<String, Object?> object, String key, String path) {
    if (!object.containsKey(key)) return null;
    final value = object[key];
    if (value is! num || value < 0) {
      note(_join(path, key), 'should be a number, 0 or more');
      return null;
    }
    return value;
  }

  Interactions? interactions(Map<String, Object?> item, String path) {
    if (!item.containsKey('interactions')) return null;
    final p = _join(path, 'interactions');
    final value = item['interactions'];
    if (value is! Map<String, Object?>) {
      note(p, 'should be an object');
      return null;
    }
    unknownFields(value, p, _interactionFields);
    return Interactions(
      repliesCount: integer(value, 'replies_count', p, required: true),
      likesCount: integer(value, 'likes_count', p, required: true),
      sharesCount: integer(value, 'shares_count', p, required: true),
      repliesUrl: url(value, 'replies_url', p),
      likesUrl: url(value, 'likes_url', p),
      sharesUrl: url(value, 'shares_url', p),
      extensions: _extensions(value),
    );
  }
}

/// Reads one Ansybl 1.1 content item, an entry with no `type`, as leniently
/// as a 1.0 item (F4): an Ansybl 1.0 item with `guid` and `prev` added
/// (ANSYBL-CORE §7.2). `null` if it has no `id`. [path] names it in notes.
({Item? item, List<SchemaNote> notes}) readItem11(
  Map<String, Object?> entry,
  String path,
) {
  final r = _Reader();
  final item = r.item(entry, path, v11: true);
  return (item: item, notes: r.notes);
}
