// dart format width=80
// ignore_for_file: unused_local_variable, unused_import
import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift_dev/api/migrations_native.dart';
import 'package:ftl/data/database.dart';
import 'package:flutter_test/flutter_test.dart';

import 'generated/schema.dart';

import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // The newest schema: every data test upgrades to it, so each released
  // schema stays tested as the schema grows (F10).
  final latest = GeneratedHelper.versions.last;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test(
    'from 0.0.1 (schema 1, no tables): every table works after upgrading',
    () async {
      final schema = await verifier.schemaAt(1);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 2);
      final now = DateTime.utc(2026, 12, 16);
      final feedId = await db
          .into(db.feeds)
          .insert(
            FeedsCompanion.insert(
              url: 'https://example.com/feed.ansybl',
              addedAt: now,
            ),
          );
      expect(await db.select(db.feeds).get(), hasLength(1));
      expect(feedId, 1);
      await db.close();
    },
  );

  test('from 0.0.1 (schema 1) to the newest: every table works', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, latest);
    final now = DateTime.utc(2026, 12, 18);
    final listId = await db
        .into(db.feedLists)
        .insert(
          FeedListsCompanion.insert(
            url: 'https://example.com/l.ansybl',
            addedAt: now,
          ),
        );
    final feedId = await db
        .into(db.feeds)
        .insert(
          FeedsCompanion.insert(
            url: 'https://example.com/feed.ansybl',
            addedAt: now,
            listId: Value(listId),
          ),
        );
    await db
        .into(db.syncStates)
        .insert(
          SyncStatesCompanion.insert(
            feedId: Value(feedId),
            stateJson: '{}',
            updatedAt: now,
          ),
        );
    await db
        .into(db.items)
        .insert(
          ItemsCompanion.insert(
            feedId: feedId,
            itemId: 'https://example.com/p/1',
            raw: '{}',
            signatureStatus: SignatureStatus.valid,
            firstSeenAt: now,
            updatedAt: now,
            guid: const Value('01KZ0V75M0XA7HCFDKGT194QJ4'),
          ),
        );
    expect((await db.select(db.items).getSingle()).guid, isNotNull);
    await db.close();
  });

  test(
    'from schema 2 (before Ansybl 1.1): every feed, item and star is kept',
    () async {
      final schema = await verifier.schemaAt(2);
      final old = v2.DatabaseAtV2(schema.newConnection());
      // 2026-12-18 in seconds, as Drift stores dates by default.
      const t = 1797552000;
      await old.customStatement(
        "INSERT INTO feeds (url, followed, title, added_at) VALUES "
        "('https://example.com/feed.ansybl', 1, 'Kept', $t), "
        "('https://example.com/gone.ansybl', 0, 'Unfollowed', $t)",
      );
      await old.customStatement(
        "INSERT INTO items (feed_id, item_id, raw, signature_status, starred, "
        "first_seen_at, updated_at) VALUES "
        "(1, 'https://example.com/p/1', '{}', 'valid', 1, $t, $t), "
        "(2, 'https://example.com/p/2', '{}', 'valid', 1, $t, $t), "
        "(1, 'https://example.com/p/3', '{}', 'mismatch', 0, $t, $t)",
      );
      await old.close();

      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, latest);
      final feeds = await db.select(db.feeds).get();
      expect(feeds.map((f) => (f.title, f.followed)), [
        ('Kept', true),
        ('Unfollowed', false),
      ]);
      final items = await db.select(db.items).get();
      expect(items.map((i) => (i.itemId, i.starred, i.guid)), [
        ('https://example.com/p/1', true, null),
        ('https://example.com/p/2', true, null),
        ('https://example.com/p/3', false, null),
      ]);
      expect(await db.select(db.syncStates).get(), isEmpty);
      await db.close();
    },
  );
}
