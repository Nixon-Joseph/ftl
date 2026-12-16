import 'package:ansybl/ansybl.dart' show supportedVersions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/main.dart';
import 'package:ftl/providers.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

Future<void> pumpApp(WidgetTester tester) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        packageInfoProvider.overrideWith(
          (ref) async => PackageInfo(
            appName: 'FTL',
            packageName: 'com.devpirates.ftl',
            version: '0.0.1',
            buildNumber: '1',
          ),
        ),
      ],
      child: const FtlApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the app starts on an empty feed list that says how to add one', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.widgetWithText(AppBar, 'FTL'), findsOneWidget);
    expect(find.text('No feeds yet'), findsOneWidget);
    expect(find.textContaining('share a link to FTL'), findsOneWidget);
  });

  testWidgets('adding a feed says it is not ready yet', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Add feed'));
    await tester.pump();

    expect(find.textContaining("isn't ready yet"), findsOneWidget);
  });

  testWidgets('About shows the version, licence and source, and goes back', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('About'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'About'), findsOneWidget);
    expect(find.text('0.0.1'), findsOneWidget);
    expect(find.text(supportedVersions.join(', ')), findsOneWidget);
    expect(find.textContaining('MIT'), findsOneWidget);
    expect(find.text('github.com/Nixon-Joseph/ftl'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('No feeds yet'), findsOneWidget);
  });

  test('the database opens at schema version 1', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(db.schemaVersion, 1);
    expect(row.read<int>('user_version'), 1);
  });
}
