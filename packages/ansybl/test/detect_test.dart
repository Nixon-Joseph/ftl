import 'dart:convert';
import 'dart:io';

import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

Map<String, Object?> doc10(Object? version) => {
  'version': ?version,
  'items': <Object?>[],
};

void main() {
  group('AnsyblVersion', () {
    test('parses the URI form and the bare form', () {
      expect(
        AnsyblVersion.tryParse('https://ansybl.org/version/1.0'),
        const AnsyblVersion(1, 0),
      );
      expect(AnsyblVersion.tryParse('1.12'), const AnsyblVersion(1, 12));
      expect(const AnsyblVersion(1, 1).uri, 'https://ansybl.org/version/1.1');
    });

    test('rejects anything else', () {
      for (final bad in [
        '',
        '1',
        '1.0.0',
        'v1.0',
        '01.0',
        'http://ansybl.org/version/1.0',
        'https://ansybl.org/version/1.0/',
        'https://example.com/version/1.0',
        ' 1.0',
      ]) {
        expect(AnsyblVersion.tryParse(bad), isNull, reason: bad);
      }
    });

    test('orders by major, then minor', () {
      final sorted = [
        const AnsyblVersion(2, 0),
        const AnsyblVersion(1, 10),
        const AnsyblVersion(1, 2),
      ]..sort();
      expect(sorted.map((v) => '$v'), ['1.2', '1.10', '2.0']);
    });
  });

  group('detectVersion', () {
    test('1.0 is read fully, in either spelling', () {
      for (final v in ['https://ansybl.org/version/1.0', '1.0']) {
        final info = detectVersion(doc10(v));
        expect(info.shape, DocumentShape.feedDocument);
        expect(info.support, Support.full);
        expect(info.declared, const AnsyblVersion(1, 0));
        expect(info.declaredText, v);
      }
    });

    test('a newer 1.x is read partially (D9)', () {
      for (final v in ['1.1', '1.2', 'https://ansybl.org/version/1.99']) {
        expect(detectVersion(doc10(v)).support, Support.partial, reason: v);
      }
    });

    test('a new major version is not read (D9)', () {
      for (final v in ['2.0', 'https://ansybl.org/version/3.4']) {
        expect(detectVersion(doc10(v)).support, Support.none, reason: v);
      }
    });

    test('a version older than any FTL knows is not read', () {
      expect(detectVersion(doc10('0.9')).support, Support.none);
    });

    test(
      'a missing or unrecognised version in the 1.0 layout is read as 1.0',
      () {
        for (final v in [null, 'one point oh', 10]) {
          final info = detectVersion(doc10(v));
          expect(info.shape, DocumentShape.feedDocument, reason: '$v');
          expect(info.support, Support.full, reason: '$v');
          expect(info.declared, isNull, reason: '$v');
        }
      },
    );

    test('a 1.1 manifest is recognised by its type (CORE §8.1)', () {
      final info = detectVersion({
        'type': 'feed_manifest',
        'version': 'https://ansybl.org/version/1.1',
      });
      expect(info.shape, DocumentShape.manifest);
      expect(info.support, Support.full);
      expect(info.declared, const AnsyblVersion(1, 1));
    });

    test('a manifest of a newer 1.x is read as 1.1; of 2.0, not at all', () {
      Support support(String v) =>
          detectVersion({'type': 'feed_manifest', 'version': v}).support;
      expect(support('https://ansybl.org/version/1.2'), Support.partial);
      expect(support('2.0'), Support.none);
      expect(
        detectVersion({'type': 'feed_manifest'}).support,
        Support.full,
        reason: 'a manifest with no version is taken as 1.1',
      );
    });

    test("the spec's example manifest is a 1.1 manifest", () {
      final manifest = File(
        'test/fixtures/1.1/spec/feeds/6c31041268f471609c79f5f2dbcc38e4a4ab2f4d416109a4e09fcf50fd0f0062/feed.ansybl',
      ).readAsStringSync();
      final info = detectVersion(jsonDecode(manifest));
      expect(info.shape, DocumentShape.manifest);
      expect(info.declared, const AnsyblVersion(1, 1));
    });

    test('a 1.1 feed list is recognised by its type (LIST §2)', () {
      final info = detectVersion({
        'type': 'feed_list',
        'version': 'https://ansybl.org/version/1.1',
      });
      expect(info.shape, DocumentShape.list);
      expect(info.support, Support.full);
    });

    test('anything else is not an Ansybl document', () {
      for (final doc in <Object?>[
        null,
        'text',
        [1, 2],
        {'version': '1.0'},
        {'version': '1.0', 'items': 'none'},
        {'rss': '2.0'},
      ]) {
        final info = detectVersion(doc);
        expect(info.shape, DocumentShape.unknown, reason: '$doc');
        expect(info.support, Support.none, reason: '$doc');
      }
    });
  });
}
