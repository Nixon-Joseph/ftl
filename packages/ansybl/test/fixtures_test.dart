// Runs every test feed in test/fixtures/<version>/ against the results
// declared in its expected.json. Fixtures are kept for good (D7): a change
// that breaks one is a bug, never a reason to edit the fixture.

import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

void main() {
  final root = Directory('test/fixtures');
  // 1.1 fixtures are feed roots, not single documents: fixtures_1_1_test.dart
  // runs them.
  final versionDirs =
      root
          .listSync()
          .whereType<Directory>()
          .where((d) => !d.path.endsWith('1.1'))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  test('fixture folders exist', () => expect(versionDirs, isNotEmpty));

  for (final dir in versionDirs) {
    final version = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
    final expected = jsonDecode(
      File('${dir.path}/expected.json').readAsStringSync(),
    ) as Map<String, Object?>;

    group('Ansybl $version fixtures', () {
      test('every fixture file has an expected result', () {
        final files = dir
            .listSync()
            .whereType<File>()
            .map((f) => f.uri.pathSegments.last)
            .where((name) => name != 'expected.json' && name != 'README.md')
            .toSet();
        final declared = expected.values
            .map((e) => (e! as Map)['file'])
            .toSet();
        expect(files, declared);
      });

      for (final MapEntry(key: name, value: raw) in expected.entries) {
        final e = raw! as Map<String, Object?>;
        test('$name: ${e['description']}', () async {
          final text = File('${dir.path}/${e['file']}').readAsStringSync();
          final result = readFeedDocument(text);

          switch (e['result']) {
            case 'unreadable':
              expect(result, isA<FeedUnreadable>());
              expect((result as FeedUnreadable).kind.name, e['unreadableKind']);
            case 'notSupported':
              expect(result, isA<FeedNotSupported>());
            case 'read':
              expect(result, isA<FeedRead>(), reason: '$result');
              final feed = (result as FeedRead).feed;
              expect(result.version.support.name, e['support']);
              expect(
                feed.notes.map((n) => n.path).toList()..sort(),
                e['notePaths'],
                reason: feed.notes.join('\n'),
              );
              final items = (e['items']! as List).cast<Map<String, Object?>>();
              expect(feed.items.map((i) => i.id), items.map((i) => i['id']));
              final checks = await checkFeed10(feed);
              for (final (i, check) in checks.indexed) {
                expect(
                  (check.status.name, check.keyFromItem),
                  (items[i]['status'], items[i]['keyFromItem']),
                  reason: '${items[i]['id']}: $check',
                );
              }
            default:
              fail('Unknown result "${e['result']}"');
          }
        });
      }
    });
  }
}
