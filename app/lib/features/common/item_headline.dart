import '../../data/database.dart';

/// What a list shows for an item: its title, or else the start of its text
/// as plain text (F8).
String itemHeadline(Item item, {int maxLength = 200}) {
  final candidates = <String?>[
    item.title,
    item.summary,
    item.contentText,
    if (item.contentMarkdown != null) plainFromMarkdown(item.contentMarkdown!),
    if (item.contentHtml != null) plainFromHtml(item.contentHtml!),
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

/// The item's body as plain text, paragraphs kept: from `content_markdown`
/// if present, else `content_html`, else `content_text` (F8).
///
/// Until the Markdown and HTML renderer lands, the item screen shows this.
String itemBodyText(Item item) {
  final text = switch (item) {
    Item(contentMarkdown: final md?) when md.trim().isNotEmpty =>
      plainFromMarkdown(md, bullets: true),
    Item(contentHtml: final html?) when html.trim().isNotEmpty => plainFromHtml(
      html,
    ),
    Item(contentText: final text?) => text,
    _ => '',
  };
  return text
      .split('\n')
      .map((line) => line.replaceAll(RegExp(r'[ \t\r\f]+'), ' ').trim())
      .join('\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

/// Plain text from HTML: block tags become line breaks, inline ones vanish,
/// common entities decode. Never rendered as HTML, so nothing here runs.
String plainFromHtml(String html) => html
    .replaceAll(
      RegExp(
        r'<(script|style)\b.*?</\1\s*>',
        caseSensitive: false,
        dotAll: true,
      ),
      ' ',
    )
    .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
    .replaceAll(
      RegExp(
        r'</?(p|div|hr|li|ul|ol|h[1-6]|blockquote|pre|table|tr|td|th)\b[^>]*>',
        caseSensitive: false,
      ),
      '\n\n',
    )
    .replaceAll(RegExp(r'<[^>]*>'), '')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&quot;', '"')
    .replaceAll('&#39;', "'")
    .replaceAll('&amp;', '&');

/// Plain text from Markdown: marks, images and link targets go; with
/// [bullets], list items keep a bullet.
String plainFromMarkdown(String markdown, {bool bullets = false}) => markdown
    // Images go entirely; links keep their text.
    .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), ' ')
    .replaceAllMapped(RegExp(r'\[([^\]]*)\]\([^)]*\)'), (m) => m[1]!)
    .replaceAllMapped(
      RegExp(r'^[ \t]{0,3}(#{1,6}|>|[-*+]|\d+[.)])[ \t]+', multiLine: true),
      (m) => bullets && RegExp(r'^[-*+]$').hasMatch(m[1]!) ? '• ' : '',
    )
    .replaceAll(RegExp(r'[*_`~]+'), '');
