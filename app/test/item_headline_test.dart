import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/features/common/item_headline.dart';

Item item({
  String? title,
  String? summary,
  String? text,
  String? markdown,
  String? html,
}) => Item(
  id: 1,
  feedId: 1,
  itemId: 'x',
  title: title,
  summary: summary,
  contentText: text,
  contentMarkdown: markdown,
  contentHtml: html,
  tagsJson: '[]',
  attachmentsJson: '[]',
  raw: '{}',
  signatureStatus: SignatureStatus.valid,
  keyFromItem: false,
  read: false,
  starred: false,
  removedByPublisher: false,
  firstSeenAt: DateTime(2026),
  updatedAt: DateTime(2026),
);

void main() {
  test('the title comes first, with whitespace collapsed', () {
    expect(itemHeadline(item(title: '  A\n  title ', text: 'x')), 'A title');
  });

  test('a blank title falls back to the summary, then the text', () {
    expect(itemHeadline(item(title: ' ', summary: 'Sum', text: 'x')), 'Sum');
    expect(itemHeadline(item(text: 'Just text')), 'Just text');
  });

  test('Markdown loses its marks, images and link targets', () {
    expect(
      itemHeadline(
        item(
          markdown:
              '# Hello **world**\n\n![a cat](https://x/c.png) See '
              '[the post](https://x/p) and `code`.\n\n- one',
        ),
      ),
      'Hello world See the post and code. one',
    );
  });

  test('HTML loses its tags, scripts and styles, and entities decode', () {
    expect(
      itemHeadline(
        item(
          html:
              '<style>p{}</style><p>Fish &amp; chips</p>'
              '<script>alert(1)</script><p>&lt;3</p>',
        ),
      ),
      'Fish & chips <3',
    );
  });

  test('long text is cut with an ellipsis; no text says so', () {
    expect(itemHeadline(item(text: 'a' * 300)), '${'a' * 200}…');
    expect(itemHeadline(item()), '(No text)');
  });
}
