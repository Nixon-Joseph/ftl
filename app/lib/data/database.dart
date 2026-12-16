import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

/// FTL's local database.
///
/// Empty for now: the tables (`feeds`, `feed_keys`, `items`, `settings`)
/// arrive in Phase 2. From FTL 0.1.0 on, every schema change bumps
/// [schemaVersion] and ships a migration with a test that upgrades from each
/// released version.
@DriftDatabase(tables: [])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// Opens the database file on the phone.
  factory AppDatabase.open() => AppDatabase(driftDatabase(name: 'ftl'));

  @override
  int get schemaVersion => 1;
}
