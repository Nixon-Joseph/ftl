// Runs every Ansybl 1.1 test feed in test/fixtures/1.1/ against the results
// declared in its expected.json. Fixtures are kept for good (D7): a change
// that breaks one is a bug, never a reason to edit the fixture.
//
// A fixture is one or more feed roots, checked in order as a reader polling
// the same feed would: each step starts from the state the one before left.
// Each root is also checked on its own and compared with what the spec's
// reference checker said of it, recorded by tool/make_fixtures_1_1.mjs.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

const _dir = 'test/fixtures/1.1';

FeedFiles filesIn(String root) => (path) async {
  final file = File('$_dir/$root/$path');
  return file.existsSync() ? Uint8List.fromList(file.readAsBytesSync()) : null;
};

/// The ids of the content items shown, oldest first: items not withdrawn
/// by a tombstone (CHUNK §9.1). An item that fails its check is still shown,
/// with a warning (D10).
List<String> shownItems(FeedTypeCheck? posts) {
  if (posts == null) return [];
  final withdrawn = {
    for (final e in posts.entries)
      if (e.kind == EntryKind.redaction) e.target,
  };
  return [
    for (final e in posts.entries)
      if (e.kind == EntryKind.item && !withdrawn.contains(e.guid))
        e.raw['id']! as String,
  ];
}

void main() {
  final expected = jsonDecode(
    File('$_dir/expected.json').readAsStringSync(),
  ) as Map<String, Object?>;

  test('every feed root in the folder has an expected result', () {
    final declared = <String>{
      for (final f in expected.values)
        for (final s in ((f! as Map)['steps'] as List? ?? const []).cast<Map>())
          s['root']! as String,
    };
    final found = <String>{
      for (final d in Directory(_dir).listSync(recursive: true))
        if (d is File && d.path.endsWith('/keys.ansybl'))
          d.parent.path.substring(_dir.length + 1),
    };
    expect(found, declared);
  });

  for (final MapEntry(key: name, value: raw) in expected.entries) {
    final f = raw! as Map<String, Object?>;
    if (f.containsKey('list')) {
      listFixture(name, f);
      continue;
    }
    final steps = (f['steps']! as List).cast<Map<String, Object?>>();

    test('$name: ${f['description']}', () async {
      // Each step from the state the step before left, while the identity
      // is the same: a new identity's feeds start new chains (CORE §9).
      final checks = <FeedRootCheck>[];
      var previous = <String, FeedTypeState>{};
      String? lastRoot;
      for (final s in steps) {
        final root = s['root']! as String;
        final sameIdentity = lastRoot?.split('/').last == root.split('/').last;
        lastRoot = root;
        final check = await checkFeedRoot11(
          filesIn(root),
          feedRoot: Uri.parse(s['url']! as String),
          previous: sameIdentity ? previous : const {},
        );
        checks.add(check);
        previous = {
          for (final MapEntry(:key, :value) in check.feeds.entries)
            if (value.state != null) key: value.state!,
        };
      }

      for (final (i, s) in steps.indexed) {
        final check = checks[i];
        final why = 'step ${i + 1}:\n${check.problems.join('\n')}';
        expect(
          {for (final p in check.problems) p.kind.name}.toList()..sort(),
          s['problems'],
          reason: why,
        );
        expect(check.stale, s['stale'], reason: why);
        final posts = check.feeds['posts'];
        expect(
          [
            for (final e in posts?.entries ?? const <Entry11>[])
              {'guid': e.guid, 'kind': e.kind.name, 'status': e.status.name},
          ],
          s['entries'],
          reason: why,
        );
        expect(shownItems(posts), s['items'], reason: why);

        final move = s['move'] as Map<String, Object?>?;
        if (move == null) {
          expect(check.movedTo, isNull, reason: why);
        } else {
          expect(check.movedTo, move['to'], reason: why);
          final decision = resolveMove(check, checks[i + 1]);
          expect(
            {
              'kind': decision.kind.name,
              'to': decision.to,
              'follow': decision.follow,
            },
            move,
            reason: decision.reason,
          );
        }
      }
    });

    test('$name: agrees with the reference checker', () async {
      for (final s in steps) {
        final alone = await checkFeedRoot11(
          filesIn(s['root']! as String),
          feedRoot: Uri.parse(s['url']! as String),
        );
        final reference = s['reference']! as Map<String, Object?>;
        // A stale cache is no failure for a reader (CHUNK §8.1).
        final agrees = alone.ok == reference['ok'];
        expect(
          agrees,
          f['differsFromReference'] == null,
          reason:
              '${s['root']}: reference ${reference['errors']}, '
              'FTL ${alone.problems}${alone.stale ? ' (stale)' : ''}',
        );
      }
    });
  }
}

Map<String, Object?> _json(String path) =>
    jsonDecode(File('$_dir/$path').readAsStringSync()) as Map<String, Object?>;

/// A feed list checked against its publisher's key bundle, and its sources
/// against the fingerprints it gives (ANSYBL-LIST §5).
void listFixture(String name, Map<String, Object?> f) {
  test('$name: ${f['description']}', () async {
    final check = await checkFeedList11(
      _json(f['list']! as String),
      _json(f['keys']! as String),
    );
    expect(
      {for (final p in check.problems) p.kind.name}.toList()..sort(),
      f['problems'],
      reason: check.problems.join('\n'),
    );
    expect(check.unlisted, f['unlisted']);
    expect(check.sources.map((s) => s.fingerprint), f['sources']);
    final reference = f['reference']! as Map<String, Object?>;
    expect(check.ok, reference['ok'], reason: '${reference['errors']}');

    for (final c in (f['sourceChecks']! as List).cast<Map<String, Object?>>()) {
      final source = check.sources.firstWhere(
        (s) => s.fingerprint == c['fingerprint'],
      );
      final root = await checkFeedRoot11(
        filesIn(c['root']! as String),
        feedRoot: Uri.parse(c['url']! as String),
      );
      expect(
        sourceMatches(source, root),
        c['matches'],
        reason: c['root'] as String,
      );
    }
  });
}
