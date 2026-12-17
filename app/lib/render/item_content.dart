import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../features/common/links.dart';
import '../images/remote_image.dart';
import 'markdown.dart';
import 'sanitizer.dart';

/// An item's body (F8): `content_markdown` if present, else `content_html`,
/// else `content_text`. Markdown and HTML go through the sanitiser before
/// they're rendered; links ask before opening.
class ItemContent extends ConsumerWidget {
  const ItemContent({super.key, required this.item});

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = Theme.of(context).textTheme.bodyLarge;
    final base = safeWebUri(item.url) ?? safeWebUri(item.itemId);
    final html = switch (item) {
      Item(contentMarkdown: final md?) when md.trim().isNotEmpty =>
        markdownToSafeHtml(md, base: base),
      Item(contentHtml: final html?) when html.trim().isNotEmpty =>
        sanitizeHtml(html, base: base),
      _ => null,
    };
    if (html == null) {
      final text = item.contentText?.trim() ?? '';
      return text.isEmpty
          ? Text(
              'This item has no text.',
              style: style?.copyWith(fontStyle: FontStyle.italic),
            )
          : Text(text, style: style);
    }
    return HtmlWidget(
      html,
      textStyle: style,
      onTapUrl: (url) async {
        final uri = safeWebUri(url);
        if (uri != null) await confirmAndOpen(context, ref, uri);
        return true;
      },
      customWidgetBuilder: (element) {
        if (element.localName != 'img') return null;
        final src = safeWebUri(element.attributes['src']);
        if (src == null) return null;
        return RemoteImage(
          url: src,
          alt: element.attributes['alt'],
          width: int.tryParse(element.attributes['width'] ?? ''),
          height: int.tryParse(element.attributes['height'] ?? ''),
        );
      },
    );
  }
}
