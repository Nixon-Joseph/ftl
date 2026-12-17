import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/render/markdown.dart';
import 'package:ftl/render/sanitizer.dart';

final base = Uri.parse('https://example.org/posts/1');

String clean(String html) => sanitizeHtml(html, base: base);

void main() {
  group('the sanitiser keeps', () {
    test('formatting, headings, lists, quotes, code and tables', () {
      const html =
          '<h2>T</h2><p><strong>b</strong> <em>i</em> <del>d</del></p>'
          '<ul><li>one</li></ul><ol start="3"><li>three</li></ol>'
          '<blockquote>q</blockquote><pre><code>x &lt; y</code></pre>'
          '<table><tr><th colspan="2">h</th></tr><tr><td>c</td></tr></table>';
      expect(
        clean(html),
        html
            .replaceAll('<table><tr>', '<table><tbody><tr>')
            .replaceAll('</tr></table>', '</tr></tbody></table>'),
      );
    });

    test('http(s) links and images, resolving relative ones', () {
      expect(
        clean('<a href="https://a.example/x" title="t">a</a>'),
        '<a href="https://a.example/x" title="t">a</a>',
      );
      expect(
        clean('<a href="/other">o</a> <img src="img/1.png" alt="A cat">'),
        '<a href="https://example.org/other">o</a> '
        '<img src="https://example.org/posts/img/1.png" alt="A cat">',
      );
    });

    test('text, escaped again on the way out', () {
      expect(clean('1 &lt; 2 &amp; "q"'), '1 &lt; 2 &amp; "q"');
    });
  });

  group('the sanitiser removes', () {
    test('scripts, styles and their content', () {
      expect(
        clean('a<script>alert(1)</script><style>p{color:red}</style>b'),
        'ab',
      );
      expect(clean('<SCRIPT SRC=//x.example/x.js></SCRIPT>ok'), 'ok');
    });

    test('event handlers, style, class and id attributes', () {
      expect(
        clean(
          '<p onclick="x()" style="position:fixed" class="c" id="i">t</p>'
          '<img src="https://e.example/i.png" onerror="x()">',
        ),
        '<p>t</p><img src="https://e.example/i.png">',
      );
    });

    test('javascript:, data:, vbscript: and mailto: addresses', () {
      for (final href in [
        'javascript:alert(1)',
        'JaVaScRiPt:alert(1)',
        ' javascript:alert(1)',
        'java\tscript:alert(1)',
        'java&#x09;script:alert(1)',
        '&#106;avascript:alert(1)',
        'data:text/html;base64,PHNjcmlwdD4=',
        'vbscript:msgbox(1)',
        'mailto:a@example.org',
      ]) {
        expect(clean('<a href="$href">t</a>'), 't', reason: href);
      }
      expect(
        clean('<img src="data:image/png;base64,AAAA" alt="pixel">'),
        'pixel',
      );
      expect(clean('<img src="javascript:x()">'), '');
    });

    test('frames, objects, forms, media and SVG with their content', () {
      expect(
        clean(
          '<iframe src="https://e.example">f</iframe>'
          '<object data="x">o</object><embed src="x">'
          '<form action="https://e.example"><input name="p"><button>Go</button></form>'
          '<video src="https://e.example/v.mp4">v</video>'
          '<svg><script>alert(1)</script><a href="https://e.example">s</a></svg>'
          '<math><mi>m</mi></math>ok',
        ),
        'ok',
      );
    });

    test('unknown elements, keeping their text', () {
      expect(
        clean('<span><font color="red">a</font></span><marquee>b</marquee>'),
        'ab',
      );
      expect(clean('<details><summary>s</summary>d</details>'), 'sd');
    });

    test('comments and anything a broken tag tries to smuggle', () {
      expect(clean('a<!-- <script>x</script> -->b'), 'ab');
      expect(clean('<p>open <b>bold'), '<p>open <b>bold</b></p>');
      expect(
        clean(
          '<a href="https://e.example/" title="x&quot;onmouseover=&quot;y">t</a>',
        ),
        '<a href="https://e.example/" title="x&quot;onmouseover=&quot;y">t</a>',
      );
      expect(clean('<img src=x onerror=alert(1)//'), '');
    });

    test('silly sizes', () {
      expect(
        clean(
          '<img src="https://e.example/i.png" width="99999" height="12px">',
        ),
        '<img src="https://e.example/i.png">',
      );
    });
  });

  group('safe web addresses', () {
    test('only absolute http(s) with a host', () {
      expect(
        safeWebUri('https://a.example/x'),
        Uri.parse('https://a.example/x'),
      );
      expect(safeWebUri('http://a.example'), Uri.parse('http://a.example'));
      expect(safeWebUri('https:///nohost'), isNull);
      expect(safeWebUri('/relative'), isNull, reason: 'no base');
      expect(safeWebUri('ftp://a.example'), isNull);
      expect(safeWebUri(''), isNull);
      expect(safeWebUri(null), isNull);
    });
  });

  group('Markdown', () {
    String render(String markdown) => markdownToSafeHtml(markdown, base: base);

    test('renders the usual syntax', () {
      expect(
        render(
          '# Hi\n\nHello **world** and [a link](https://a.example).\n\n- one\n- two\n',
        ),
        '<h1>Hi</h1>\n<p>Hello <strong>world</strong> and '
        '<a href="https://a.example">a link</a>.</p>\n'
        '<ul>\n<li>one</li>\n<li>two</li>\n</ul>\n',
      );
    });

    test('GitHub extras: tables, strikethrough, autolinks', () {
      final html = render('~~old~~ https://a.example\n\n| a |\n| - |\n| 1 |\n');
      expect(html, contains('<del>old</del>'));
      expect(
        html,
        contains('<a href="https://a.example">https://a.example</a>'),
      );
      expect(html, contains('<td>1</td>'));
    });

    test('drops raw HTML: inline tags go, block HTML becomes text', () {
      expect(render('a <b onclick="x()">bold</b> c'), '<p>a bold c</p>\n');
      expect(
        render('<div class="x"><p>Block <i>text</i></p></div>\n\nafter'),
        contains('<p>Block text</p>'),
      );
      expect(render('<script>alert(1)</script>'), isNot(contains('alert')));
    });

    test('unsafe Markdown links and images lose their address', () {
      expect(render('[x](javascript:alert(1))'), '<p>x</p>\n');
      expect(render('![a cat](data:image/png;base64,AAAA)'), '<p>a cat</p>\n');
      expect(
        render('![a cat](cat.png)'),
        '<p><img src="https://example.org/posts/cat.png" alt="a cat"></p>\n',
      );
    });

    test('code keeps its characters as text', () {
      expect(
        render('`<script>`\n\n```\na < b && c\n```\n'),
        '<p><code>&lt;script&gt;</code></p>\n'
        '<pre><code>a &lt; b &amp;&amp; c\n</code></pre>\n',
      );
    });
  });
}
