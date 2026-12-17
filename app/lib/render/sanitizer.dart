import 'dart:convert';

import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

/// Elements kept as they are (with only the attributes in [_attributes]).
const _allowed = {
  'p', 'br', 'hr', 'div', //
  'h1', 'h2', 'h3', 'h4', 'h5', 'h6',
  'strong', 'b', 'em', 'i', 'u', 's', 'del', 'ins', 'strike',
  'sub', 'sup', 'small', 'mark', 'abbr', 'q', 'cite',
  'code', 'pre', 'kbd', 'samp', 'blockquote',
  'ul', 'ol', 'li', 'dl', 'dt', 'dd',
  'table', 'thead', 'tbody', 'tfoot', 'tr', 'th', 'td', 'caption',
  'figure', 'figcaption', 'a', 'img',
};

/// Elements dropped with everything inside them: active content, embedded
/// documents, forms, media and document metadata.
const _dropped = {
  'script', 'style', 'noscript', 'template', //
  'iframe', 'frame', 'frameset', 'object', 'embed', 'applet', 'param',
  'form', 'input', 'button', 'select', 'option', 'optgroup', 'textarea',
  'label', 'fieldset', 'legend', 'datalist', 'output', 'dialog',
  'svg', 'math', 'canvas', 'map', 'area',
  'audio', 'video', 'source', 'track', 'picture',
  'head', 'title', 'meta', 'link', 'base',
};

const _void = {'br', 'hr', 'img'};

/// Attributes kept per element; every other attribute (style, class, id,
/// event handlers...) goes.
const _attributes = {
  'a': {'href', 'title'},
  'img': {'src', 'alt', 'title', 'width', 'height'},
  'ol': {'start'},
  'td': {'colspan', 'rowspan'},
  'th': {'colspan', 'rowspan'},
  'abbr': {'title'},
};

const _numeric = {'width', 'height', 'start', 'colspan', 'rowspan'};

/// Makes HTML from a feed safe to render (F8): only the allow-listed
/// elements and attributes survive, everything is re-serialised from the
/// parsed tree, and links and images keep only `http(s)` addresses
/// (relative ones resolved against [base], the item's address).
///
/// Unknown elements are unwrapped, keeping their text; scripts, styles,
/// frames, forms and media are dropped with their content.
String sanitizeHtml(String html, {Uri? base}) {
  final fragment = html_parser.parseFragment(html);
  final out = StringBuffer();
  for (final node in fragment.nodes) {
    _write(node, out, base);
  }
  return out.toString();
}

/// [value] as an absolute `http(s)` address, resolved against [base], or
/// null for anything else (`javascript:`, `data:`, `mailto:`...).
Uri? safeWebUri(String? value, {Uri? base}) {
  if (value == null) return null;
  // Browsers ignore control characters and spaces in a scheme
  // ("java\tscript:"); strip them before deciding.
  final cleaned = value.replaceAll(RegExp(r'[\x00-\x20\x7f]'), '');
  if (cleaned.isEmpty) return null;
  var uri = Uri.tryParse(cleaned);
  if (uri == null) return null;
  if (!uri.hasScheme) {
    if (base == null) return null;
    uri = base.resolveUri(uri);
  }
  if (!(uri.isScheme('https') || uri.isScheme('http')) || uri.host.isEmpty) {
    return null;
  }
  return uri;
}

const _text = HtmlEscape(HtmlEscapeMode.element);
const _attr = HtmlEscape(HtmlEscapeMode.attribute);

void _write(Node node, StringBuffer out, Uri? base) {
  switch (node) {
    case Text(:final data):
      out.write(_text.convert(data));
    case Element():
      _writeElement(node, out, base);
    default:
      // Comments, doctypes and processing instructions go.
      break;
  }
}

void _writeChildren(Element e, StringBuffer out, Uri? base) {
  for (final child in e.nodes) {
    _write(child, out, base);
  }
}

void _writeElement(Element e, StringBuffer out, Uri? base) {
  final tag = e.localName?.toLowerCase() ?? '';
  // Anything outside the HTML namespace (SVG, MathML) is dropped.
  if (_dropped.contains(tag) ||
      (e.namespaceUri != null &&
          e.namespaceUri != 'http://www.w3.org/1999/xhtml')) {
    return;
  }
  if (!_allowed.contains(tag)) {
    _writeChildren(e, out, base);
    return;
  }

  final attrs = <String, String>{};
  for (final MapEntry(:key, :value) in e.attributes.entries) {
    final name = '$key'.toLowerCase();
    if (!(_attributes[tag]?.contains(name) ?? false)) continue;
    if (_numeric.contains(name)) {
      final n = int.tryParse(value.trim());
      if (n == null || n < 0 || n > 10000) continue;
      attrs[name] = '$n';
    } else if (name == 'href' || name == 'src') {
      final uri = safeWebUri(value, base: base);
      if (uri == null) continue;
      attrs[name] = '$uri';
    } else {
      attrs[name] = value;
    }
  }

  // A link without a safe address keeps its text; an image without one
  // goes, leaving its description.
  if (tag == 'a' && !attrs.containsKey('href')) {
    _writeChildren(e, out, base);
    return;
  }
  if (tag == 'img' && !attrs.containsKey('src')) {
    final alt = attrs['alt']?.trim() ?? '';
    if (alt.isNotEmpty) out.write(_text.convert(alt));
    return;
  }

  out.write('<$tag');
  for (final MapEntry(:key, :value) in attrs.entries) {
    out.write(' $key="${_attr.convert(value)}"');
  }
  out.write('>');
  if (_void.contains(tag)) return;
  _writeChildren(e, out, base);
  out.write('</$tag>');
}
