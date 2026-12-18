import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/trust/integrity.dart';

void main() {
  test('checks11 puts each problem under what it is about (F11)', () {
    final rows = checks11(
      [
        (kind: 'signature', where: 'posts/chunk/000001.ansybl:3', message: 'x'),
        (kind: 'chain', where: 'posts/chunk/000001.ansybl:4', message: 'y'),
        (kind: 'signature', where: 'feed.ansybl', message: 'z'),
      ],
      oldestChunk: 0,
      newestChunk: 1,
    );
    final byName = {for (final r in rows) r.what: r};
    expect(byName.keys, [
      'Key bundle',
      'Manifest',
      'Head',
      'Index',
      'Chunk 0',
      'Chunk 1 (open)',
      'Chain',
    ]);
    expect(byName['Manifest']!.problem?.message, 'z');
    expect(byName['Chunk 1 (open)']!.problem?.message, 'x');
    expect(byName['Chain']!.problem?.message, 'y');
    expect(byName['Chunk 0']!.problem, isNull);
    expect(byName['Key bundle']!.problem, isNull);
  });

  test('feedProblems leaves out an item\'s own signature', () {
    expect(
      feedProblems([
        (kind: 'signature', where: 'posts/chunk/000001.ansybl:3', message: 'x'),
        (kind: 'signature', where: 'feed.ansybl', message: 'z'),
      ]).map((p) => p.message),
      ['z'],
    );
  });
}
