import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/render/item_content.dart';
import 'package:material_ui/material_ui.dart';

/// Every item body in the DevelGame snapshots renders without an error.
void main() {
  for (final name in [
    'develgame-project-2026-12-16',
    'develgame-personal-2026-12-16',
  ]) {
    final feed = jsonDecode(
      File('../packages/ansybl/test/fixtures/1.0/$name.ansybl')
          .readAsStringSync(),
    ) as Map<String, Object?>;
    for (final (i, raw) in (feed['items']! as List).indexed) {
      final json = raw as Map<String, Object?>;
      testWidgets('$name item $i', (tester) async {
        final item = Item(
          id: i,
          feedId: 1,
          itemId: json['id']! as String,
          url: json['url'] as String?,
          contentText: json['content_text'] as String?,
          contentHtml: json['content_html'] as String?,
          contentMarkdown: json['content_markdown'] as String?,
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
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(child: ItemContent(item: item)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(ItemContent), findsOneWidget);
      });
    }
  }
}
