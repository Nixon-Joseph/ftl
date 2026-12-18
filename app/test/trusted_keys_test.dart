import 'package:ansybl/ansybl.dart' show SignatureStatus;
import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/features/common/version_messages.dart';
import 'package:ftl/trust/labels.dart';
import 'package:ftl/trust/trusted_keys.dart';

void main() {
  late AppDatabase db;
  final now = DateTime.utc(2026, 12, 18);
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> feed(String url, {required bool followed}) => db
      .into(db.feeds)
      .insert(
        FeedsCompanion.insert(
          url: url,
          addedAt: now,
          followed: Value(followed),
        ),
      );

  Future<void> key(int feedId, String key, KeyStatus status) => db
      .into(db.feedKeys)
      .insert(
        FeedKeysCompanion.insert(
          feedId: feedId,
          key: key,
          status: status,
          firstSeenAt: now,
          lastSeenAt: now,
        ),
      );

  Item item(int feedId, String? signedBy, [SignatureStatus? status]) => Item(
    id: 1,
    feedId: feedId,
    itemId: 'x',
    raw: '{}',
    signatureStatus: status ?? SignatureStatus.valid,
    signedBy: signedBy,
    keyFromItem: false,
    read: false,
    starred: false,
    removedByPublisher: false,
    firstSeenAt: now,
    updatedAt: now,
    tagsJson: '[]',
    attachmentsJson: '[]',
  );

  test('labels from trusted keys (D12, D16)', () async {
    final a = await feed('https://a.example/f', followed: true);
    final b = await feed('https://b.example/f', followed: false);
    await key(a, 'ed25519:A', KeyStatus.trusted);
    await key(a, 'ed25519:A2', KeyStatus.pending);
    await key(b, 'ed25519:B', KeyStatus.trusted);

    final keys = await watchTrustedKeys(db).first;
    expect(keys.labelOf(item(a, 'ed25519:A')), ItemLabel.verified);
    // A pending key isn't trusted until the person says so (D16).
    expect(keys.labelOf(item(a, 'ed25519:A2')), ItemLabel.unknownKey);
    // An unfollowed feed's key verifies only its own (starred) items.
    expect(keys.labelOf(item(b, 'ed25519:B')), ItemLabel.verified);
    expect(keys.labelOf(item(a, 'ed25519:B')), ItemLabel.unknownKey);
    expect(
      keys.labelOf(item(a, 'ed25519:A', SignatureStatus.mismatch)),
      ItemLabel.mismatch,
    );
    expect(
      keys.labelOf(item(a, null, SignatureStatus.malformed)),
      ItemLabel.unchecked,
    );
  });

  test('in a newer 1.x, a failed check is "couldn\'t be checked" (D9)', () {
    expect(
      labelFor(
        status: SignatureStatus.mismatch,
        signedBy: 'ed25519:A',
        trustedKeys: {'ed25519:A'},
        partialSupport: true,
      ),
      ItemLabel.unchecked,
    );
    expect(
      labelFor(
        status: SignatureStatus.valid,
        signedBy: 'ed25519:A',
        trustedKeys: {'ed25519:A'},
        partialSupport: true,
      ),
      ItemLabel.verified,
    );
  });

  test('version names', () {
    expect(versionName('https://ansybl.org/version/1.2'), 'Ansybl 1.2');
    expect(versionName('2.0'), 'Ansybl 2.0');
    expect(versionName('soon'), 'a newer version');
    expect(versionName(null), 'a newer version');
  });
}
