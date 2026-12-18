import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/features/item/item_details.dart';

Item item({
  String tags = '[]',
  String attachments = '[]',
  String? interactions,
}) => Item(
  id: 1,
  feedId: 1,
  itemId: 'x',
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
            '{"url":"https://x/c.png","mime_type":"image/png","title":"C",'
            '"duration_in_seconds":3723.4,"data_uri":"data:image/png;base64,AA=="}]',
      ).attachments;
      // The unsigned title never stands in for the signed address (F7).
      expect([for (final a in list) a.fileName], ['a.pdf', 'c.png']);
      expect(list.first.unsignedDetails, isEmpty);
      expect(list.last.unsignedDetails, '“C” · 1:02:03');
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
      expect(formatDuration(65), '1:05');
      expect(formatDuration(3723), '1:02:03');
    });
  });
}
