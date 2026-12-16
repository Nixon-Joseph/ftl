import 'dart:io';

import 'package:test/test.dart';

import '../bin/check.dart' as cli;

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
}
