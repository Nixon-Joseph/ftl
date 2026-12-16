import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/main.dart';
import 'package:ftl/providers.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the app starts on the feed list', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(db)],
        child: const FtlApp(),
      ),
    );

    expect(find.widgetWithText(AppBar, 'FTL'), findsOneWidget);
  });

  test('the database opens at schema version 1', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(db.schemaVersion, 1);
    expect(row.read<int>('user_version'), 1);
  });
}
