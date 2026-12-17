import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/features/common/item_headline.dart';
import 'package:ftl/features/item/item_details.dart';

Item item({
  String tags = '[]',
  String attachments = '[]',
  String? interactions,
  String? text,
  String? markdown,
  String? html,
}) => Item(
  id: 1,
  feedId: 1,
  itemId: 'x',
  contentText: text,
  contentMarkdown: markdown,
  contentHtml: html,
  tagsJson: tags,
  attachmentsJson: attachments,
  interactionsJson: interactions,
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
  group('body text', () {
    test('Markdown comes first, then HTML, then text', () {
      expect(
        itemBodyText(item(markdown: '*md*', html: '<p>h</p>', text: 't')),
        'md',
      );
      expect(itemBodyText(item(html: '<p>h</p>', text: 't')), 'h');
      expect(itemBodyText(item(markdown: '  ', text: 't')), 't');
    });

    test('HTML keeps paragraphs and line breaks, never runs anything', () {
      expect(
        itemBodyText(
          item(
            html:
                '<h2>Title</h2><p>One <em>two</em><br>three</p>'
                '<script>alert(1)</script><p onclick="x()">Four</p>',
          ),
        ),
        'Title\n\nOne two\nthree\n\nFour',
      );
    });

    test('Markdown lists keep a bullet', () {
      expect(
        itemBodyText(item(markdown: 'Hello **world**.\n\n- one\n- two\n')),
        'Hello world.\n\n• one\n• two',
      );
    });
  });

  group('unsigned details, read leniently', () {
    test('tags: strings only, trimmed', () {
      expect(item(tags: '["a", 3, " b ", ""]').tags, ['a', 'b']);
      expect(item(tags: 'not json').tags, isEmpty);
    });

    test('attachments need a web url and a type', () {
      final list = item(
        attachments:
            '[{"url":"https://x/a.pdf","mime_type":"application/pdf",'
            '"size_in_bytes":2500000},'
            '{"url":"javascript:alert(1)","mime_type":"text/html"},'
            '{"url":"https://x/b.png"},'
            '{"url":"https://x/c.png","mime_type":"image/png","title":"C"}]',
      ).attachments;
      expect([for (final a in list) a.displayName], ['a.pdf', 'C']);
      expect(list.first.sizeInBytes, 2500000);
      expect(list.last.isImage, isTrue);
    });

    test('interactions: bad counts are 0, bad links are dropped', () {
      final i = item(
        interactions:
            '{"replies_count":-1,"likes_count":"7","shares_count":3,'
            '"likes_url":"ftp://x","shares_url":"https://x/s"}',
      ).interactions!;
      expect([i.replies, i.likes, i.shares], [0, 0, 3]);
      expect(i.likesUrl, isNull);
      expect(i.sharesUrl, Uri.parse('https://x/s'));
      expect(item().interactions, isNull);
    });

    test('sizes', () {
      expect(formatBytes(1), '1 byte');
      expect(formatBytes(999), '999 bytes');
      expect(formatBytes(48213), '48 KB');
      expect(formatBytes(2500000), '2.5 MB');
    });
  });
}
