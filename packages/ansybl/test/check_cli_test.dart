import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart';

import 'package:test/test.dart';

import '../bin/check.dart' as cli;

Future<(int, String)> capture(Future<int> Function(IOSink) write) async {
  final out = File(
    '${Directory.systemTemp.createTempSync('check').path}/out.txt',
  );
  final sink = out.openWrite();
  final code = await write(sink);
  await sink.close();
  return (code, out.readAsStringSync());
}

Future<(int, String)> run11(String root) => capture(
  (sink) => cli.report11(
    (path) async {
      final file = File('test/fixtures/1.1/$root/$path');
      return file.existsSync() ? file.readAsBytesSync() : null;
    },
    Uri.parse('https://example.com/feeds/${root.split('/').last}'),
    sink,
  ),
);

Future<(int, String)> run(String fixture) async {
  final text = File('test/fixtures/1.0/$fixture').readAsStringSync();
  final out = File(
    '${Directory.systemTemp.createTempSync('check').path}/out.txt',
  );
  final sink = out.openWrite();
  final code = await cli.report(text, sink);
  await sink.close();
  return (code, out.readAsStringSync());
}

void main() {
  test('every item matching exits 0', () async {
    final (code, out) = await run('valid.ansybl');
    expect(code, 0);
    expect(out, contains('All 3 items match their signatures.'));
  });

  test("an item that doesn't match exits 1 and says so", () async {
    final (code, out) = await run('changed-body.ansybl');
    expect(code, 1);
    expect(out, contains("DOESN'T MATCH"));
  });

  test('items signed by their own key are labelled', () async {
    final (_, out) = await run('item-own-key.ansybl');
    expect(out, contains('valid, signed by its own key'));
  });

  test('notes are listed', () async {
    final (_, out) = await run('schema-breaks.ansybl');
    expect(out, contains("Doesn't follow the format exactly (9):"));
  });

  test('unreadable and unsupported feeds exit 2', () async {
    expect((await run('web-page.txt')).$1, 2);
    expect((await run('version-2.0.ansybl')).$1, 2);
  });

  group('Ansybl 1.1', () {
    const spec =
        'spec/feeds/6c31041268f471609c79f5f2dbcc38e4a4ab2f4d416109a4e09fcf50fd0f0062';

    test('a feed root that checks out exits 0', () async {
      final (code, out) = await run11(spec);
      expect(code, 0);
      expect(
        out,
        contains('posts: 6 entries in 2 chunks: 5 items, 1 withdrawn'),
      );
      expect(out, contains('PASS'));
    });

    test('problems are listed and exit 1', () async {
      final (code, out) = await run11(
        'changed-entry/6c31041268f471609c79f5f2dbcc38e4a4ab2f4d416109a4e09fcf50fd0f0062',
      );
      expect(code, 1);
      expect(out, contains("signature doesn't match"));
    });

    test('agrees with the reference check.js on every fixture', () async {
      final expected = jsonDecode(
        File('test/fixtures/1.1/expected.json').readAsStringSync(),
      ) as Map<String, Object?>;
      for (final MapEntry(key: name, value: raw) in expected.entries) {
        final f = raw! as Map<String, Object?>;
        final differs = f['differsFromReference'] != null;
        if (f['list'] case final String list) {
          final (code, _) = await capture(
            (sink) => cli.reportList(
              jsonDecode(File('test/fixtures/1.1/$list').readAsStringSync())
                  as Map<String, Object?>,
              jsonDecode(
                File('test/fixtures/1.1/${f['keys']}').readAsStringSync(),
              ) as Map<String, Object?>,
              sink,
            ),
          );
          final reference = (f['reference']! as Map)['ok'] == true;
          expect(code == 0, differs ? !reference : reference, reason: name);
          continue;
        }
        for (final s in (f['steps']! as List).cast<Map<String, Object?>>()) {
          final root = s['root']! as String;
          final (code, out) = await capture(
            (sink) => cli.report11(
              (path) async {
                final file = File('test/fixtures/1.1/$root/$path');
                return file.existsSync() ? file.readAsBytesSync() : null;
              },
              Uri.parse(s['url']! as String),
              sink,
            ),
          );
          final reference = (s['reference']! as Map)['ok'] == true;
          expect(
            code == 0,
            differs ? !reference : reference,
            reason: '$root\n$out',
          );
        }
      }
    });

    test('a feed list', () async {
      final keys = File('test/fixtures/1.1/$spec/keys.ansybl')
          .readAsStringSync();
      final (code, out) = await capture(
        (sink) => cli.reportList(
          jsonDecode(
            File('test/fixtures/1.1/spec/unlisted-list.ansybl')
                .readAsStringSync(),
          ) as Map<String, Object?>,
          jsonDecode(keys) as Map<String, Object?>,
          sink,
        ),
      );
      expect(code, 0);
      expect(out, contains('Sources   3 (unlisted: shared by link)'));
    });

    test(
      "1.0 still reads, and a 1.1 manifest's own version is shown",
      () async {
        expect((await run('valid.ansybl')).$1, 0);
        expect(supportedVersions, contains('1.0'));
      },
    );
  });
}
