import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'database.steps.dart';
import 'tables.dart';

export 'tables.dart';

part 'database.g.dart';

/// FTL's local database.
///
/// Every schema change bumps [schemaVersion], adds a step to [migration], and
/// is snapshotted with `dart run drift_dev make-migrations`, which also
/// writes tests upgrading from every earlier version (F10). Version 1 (FTL
/// 0.0.1) had no tables.
@DriftDatabase(
  tables: [Feeds, FeedKeys, Items, Settings, SyncStates, FeedLists],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the database file on the phone.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'ftl'));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: stepByStep(
      // FTL 0.0.1 shipped schema 1, with no tables.
      from1To2: (m, schema) async {
        for (final entity in schema.entities) {
          await m.create(entity);
        }
      },
      // Ansybl 1.1 (Phase 6): an item's guid, each 1.1 feed's state, and
      // feed lists (D42).
      from2To3: (m, schema) async {
        await m.addColumn(schema.items, schema.items.guid);
        await m.createTable(schema.feedLists);
        await m.addColumn(schema.feeds, schema.feeds.listId);
        await m.createTable(schema.syncStates);
      },
    ),
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
