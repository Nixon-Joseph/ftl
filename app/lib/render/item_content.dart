import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:material_ui/material_ui.dart';

import '../data/database.dart';
import '../features/common/links.dart';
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
        return ImagePlaceholder(url: src, alt: element.attributes['alt']);
      },
    );
  }
}

/// Where a remote image goes until image loading comes (D19): its
/// description and host, opening the image in the browser when tapped.
class ImagePlaceholder extends ConsumerWidget {
  const ImagePlaceholder({super.key, required this.url, this.alt});

  final Uri url;
  final String? alt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final description = alt?.trim() ?? '';
    return Semantics(
      button: true,
      label: description.isEmpty ? 'Image from ${url.host}' : description,
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Material(
          color: scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(8),
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => confirmAndOpen(context, ref, url),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.image_outlined, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(description.isEmpty ? 'Image' : description),
                        Text(
                          url.host,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
