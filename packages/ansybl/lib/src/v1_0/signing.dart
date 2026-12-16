/// What a 1.0 item's signature covers.
///
/// A port of the reference code (`schema/parser.js` `_createItemObject`, then
/// `schema/canonicalizer.js` `_createItemSignatureData`), quirks included:
///
/// - `id`, `url` and `date_published` are always included, even if `null`;
///   if one is absent, the reference can't build the data at all.
/// - The item's own `author`, if truthy, as `name`, `public_key`, and `url`
///   only if truthy.
/// - `content_text`, `content_html`, `content_markdown`, `title`, `summary`
///   and `in_reply_to`, each only if truthy: JavaScript truthiness, so `""`
///   and `0` are left out.
/// - `attachments`, if a non-empty list: each reduced to `url` and
///   `mime_type`, plus `size_in_bytes` and `alt_text` if truthy.
///
/// Everything else (`date_modified`, `tags`, `interactions`, `uuid`,
/// extension fields, the author's `avatar`, an attachment's other fields) is
/// not covered.
library;

/// The reference code couldn't build signing data for an item, so its
/// signature can't be checked.
class SigningDataException implements Exception {
  const SigningDataException(this.message);

  final String message;

  @override
  String toString() => 'SigningDataException: $message';
}

/// JavaScript truthiness for decoded JSON values.
bool jsTruthy(Object? value) => switch (value) {
  null || false || '' => false,
  num n => n != 0 && !n.isNaN,
  _ => true,
};

/// In JavaScript, reading a missing property gives `undefined`, which the
/// reference canonicalizer refuses; `null` is a value like any other.
Object? _required(Map<String, Object?> object, String key, String where) {
  if (!object.containsKey(key)) {
    throw SigningDataException('$where has no "$key"');
  }
  return object[key];
}

/// The object a 1.0 item's signature is made over, before canonicalization.
///
/// Throws [SigningDataException] where the reference code fails.
Map<String, Object?> itemSigningData10(Map<String, Object?> item) {
  final data = <String, Object?>{
    'date_published': _required(item, 'date_published', 'The item'),
    'id': _required(item, 'id', 'The item'),
    'url': _required(item, 'url', 'The item'),
  };

  final author = item['author'];
  if (jsTruthy(author)) {
    if (author is! Map<String, Object?>) {
      throw const SigningDataException("The item's author is not an object");
    }
    data['author'] = {
      'name': _required(author, 'name', "The item's author"),
      'public_key': _required(author, 'public_key', "The item's author"),
      if (jsTruthy(author['url'])) 'url': author['url'],
    };
  }

  for (final key in const [
    'content_text',
    'content_html',
    'content_markdown',
    'title',
    'summary',
    'in_reply_to',
  ]) {
    if (jsTruthy(item[key])) data[key] = item[key];
  }

  final attachments = item['attachments'];
  if (jsTruthy(attachments)) {
    if (attachments is! List) {
      throw const SigningDataException('The attachments are not a list');
    }
    if (attachments.isNotEmpty) {
      data['attachments'] = [
        for (final (i, a) in attachments.indexed)
          if (a is! Map<String, Object?>)
            throw SigningDataException('Attachment $i is not an object')
          else
            {
              'url': _required(a, 'url', 'Attachment $i'),
              'mime_type': _required(a, 'mime_type', 'Attachment $i'),
              if (jsTruthy(a['size_in_bytes']))
                'size_in_bytes': a['size_in_bytes'],
              if (jsTruthy(a['alt_text'])) 'alt_text': a['alt_text'],
            },
      ];
    }
  }

  return data;
}
