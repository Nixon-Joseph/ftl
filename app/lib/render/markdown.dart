import 'dart:convert';

import 'package:markdown/markdown.dart' as md;

import '../features/common/item_headline.dart' show plainFromHtml;
import 'sanitizer.dart';

/// Markdown to safe HTML (F8): GitHub-flavoured Markdown, with any raw HTML
/// in it dropped (inline tags vanish, keeping their text; HTML blocks become
/// plain paragraphs), then the same sanitiser as `content_html`.
String markdownToSafeHtml(String markdown, {Uri? base}) {
  final html = md.markdownToHtml(
    markdown,
    extensionSet: md.ExtensionSet.gitHubFlavored,
    blockSyntaxes: const [_HtmlBlockAsText()],
    inlineSyntaxes: [_DropInlineHtml()],
  );
  return sanitizeHtml(html, base: base);
}

/// An HTML block becomes a paragraph of its text.
class _HtmlBlockAsText extends md.HtmlBlockSyntax {
  const _HtmlBlockAsText();

  @override
  md.Node parse(md.BlockParser parser) {
    final raw = (super.parse(parser) as md.Text).text;
    final text = plainFromHtml(raw).replaceAll(RegExp(r'\s+'), ' ').trim();
    return text.isEmpty
        ? md.Text('')
        : md.Element('p', [md.Text(const HtmlEscape().convert(text))]);
  }
}

/// An inline HTML tag is dropped; the text around and between tags stays.
class _DropInlineHtml extends md.InlineHtmlSyntax {
  @override
  bool onMatch(md.InlineParser parser, Match match) => true;
}
