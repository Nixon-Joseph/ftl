import '../../data/database.dart';

/// What a list shows for an item: its title, or else the start of its text
/// as plain text (F8).
String itemHeadline(Item item, {int maxLength = 200}) {
  final candidates = <String?>[
    item.title,
    item.summary,
    item.contentText,
    if (item.contentMarkdown != null) _plainFromMarkdown(item.contentMarkdown!),
    if (item.contentHtml != null) _plainFromHtml(item.contentHtml!),
  ];
  for (final c in candidates) {
    final text = c?.replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
    if (text.isEmpty) continue;
    return text.length <= maxLength
        ? text
        : '${text.substring(0, maxLength).trimRight()}…';
  }
  return '(No text)';
}

/// Only for a one-line preview: the item screen renders the real thing.
String _plainFromHtml(String html) => html
    .replaceAll(
      RegExp(
        r'<(script|style)\b.*?</\1\s*>',
        caseSensitive: false,
        dotAll: true,
      ),
      ' ',
    )
    // Block tags separate words; inline ones (em, a, ...) don't.
    .replaceAll(
      RegExp(
        r'</?(p|div|br|hr|li|ul|ol|h[1-6]|blockquote|pre|table|tr|td|th)\b[^>]*>',
        caseSensitive: false,
      ),
      ' ',
    )
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

String _plainFromMarkdown(String markdown) => markdown
    // Images go entirely; links keep their text.
    .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), ' ')
    .replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (m) => m[1]!)
    .replaceAll(
      RegExp(r'^\s{0,3}(#{1,6}|>|[-*+]|\d+[.)])\s+', multiLine: true),
      '',
    )
    .replaceAll(RegExp(r'[*_`~]+'), '');
