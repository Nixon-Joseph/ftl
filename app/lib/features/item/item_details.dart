import 'dart:convert';

import '../../data/database.dart';

/// An item's attachment, as published (F8). Only `url`, `mime_type`,
/// `size_in_bytes` and `alt_text` are covered by the signature (F7).
///
/// `data_uri` is never read: it isn't signed, so its picture can't be shown
/// as part of the post ([[Ansybl Notes]]).
final class Attachment {
  const Attachment({
    required this.url,
    required this.mimeType,
    this.title,
    this.sizeInBytes,
    this.width,
    this.height,
    this.altText,
    this.durationInSeconds,
  });

  final Uri url;
  final String mimeType;
  final String? title;
  final int? sizeInBytes;

  /// Sizes on screen: not covered by the signature, used only for layout.
  final int? width;
  final int? height;
  final String? altText;

  /// Not covered by the signature.
  final num? durationInSeconds;

  bool get isImage => mimeType.startsWith('image/');

  /// The file name from the (signed) address, else its host. The
  /// publisher's [title] isn't signed, so it never stands in for this.
  String get fileName =>
      url.pathSegments.where((s) => s.isNotEmpty).lastOrNull ?? url.host;

  /// What the signature doesn't cover, for showing as such: the title and
  /// the duration. Empty when the attachment has neither.
  String get unsignedDetails => [
    if (title?.trim() case final t? when t.isNotEmpty) '“$t”',
    if (durationInSeconds case final d? when d > 0) formatDuration(d),
  ].join(' · ');
}

/// 1:05, 1:02:03.
String formatDuration(num seconds) {
  final total = seconds.round();
  final h = total ~/ 3600, m = total % 3600 ~/ 60, s = total % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

final class Interactions {
  const Interactions({
    required this.replies,
    required this.likes,
    required this.shares,
    this.repliesUrl,
    this.likesUrl,
    this.sharesUrl,
  });

  final int replies;
  final int likes;
  final int shares;
  final Uri? repliesUrl;
  final Uri? likesUrl;
  final Uri? sharesUrl;
}

/// The item's tags, attachments and interactions, read leniently from what
/// was stored: anything malformed is left out rather than failing.
extension ItemDetails on Item {
  List<String> get tags => [
    for (final t in _decode(tagsJson) as List? ?? const [])
      if (t is String && t.trim().isNotEmpty) t.trim(),
  ];

  List<Attachment> get attachments => [
    for (final a in _decode(attachmentsJson) as List? ?? const [])
      if (a case {'url': final Object? u, 'mime_type': final String type})
        if (webUri(u) case final url?)
          Attachment(
            url: url,
            mimeType: type,
            title: a['title'] is String ? a['title'] as String : null,
            width: a['width'] is int ? a['width'] as int : null,
            height: a['height'] is int ? a['height'] as int : null,
            sizeInBytes: a['size_in_bytes'] is int
                ? a['size_in_bytes'] as int
                : null,
            altText: a['alt_text'] is String ? a['alt_text'] as String : null,
            durationInSeconds: a['duration_in_seconds'] is num
                ? a['duration_in_seconds'] as num
                : null,
          ),
  ];

  Interactions? get interactions {
    final json = interactionsJson;
    if (json == null) return null;
    final m = _decode(json);
    if (m is! Map) return null;
    int count(String key) => switch (m[key]) {
      final int n when n >= 0 => n,
      _ => 0,
    };
    return Interactions(
      replies: count('replies_count'),
      likes: count('likes_count'),
      shares: count('shares_count'),
      repliesUrl: webUri(m['replies_url']),
      likesUrl: webUri(m['likes_url']),
      sharesUrl: webUri(m['shares_url']),
    );
  }
}

/// [value] as an absolute http(s) address, or null.
Uri? webUri(Object? value) {
  if (value is! String) return null;
  final uri = Uri.tryParse(value.trim());
  if (uri == null || !uri.hasAuthority) return null;
  return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
}

Object? _decode(String json) {
  try {
    return jsonDecode(json);
  } on FormatException {
    return null;
  }
}

/// A size such as "1.2 MB".
String formatBytes(int bytes) {
  const units = ['bytes', 'KB', 'MB', 'GB'];
  var size = bytes.toDouble();
  var unit = 0;
  while (size >= 1000 && unit < units.length - 1) {
    size /= 1000;
    unit++;
  }
  if (unit == 0) return bytes == 1 ? '1 byte' : '$bytes bytes';
  return '${size.toStringAsFixed(size < 10 ? 1 : 0)} ${units[unit]}';
}
