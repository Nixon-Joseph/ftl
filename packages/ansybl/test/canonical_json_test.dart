import 'dart:convert';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

/// The double whose IEEE 754 bits are [hex], as RFC 8785 Appendix B gives them.
double fromBits(String hex) =>
    (ByteData(8)
          ..setUint32(0, int.parse(hex.substring(0, 8), radix: 16))
          ..setUint32(4, int.parse(hex.substring(8), radix: 16)))
        .getFloat64(0);

void main() {
  group('RFC 8785 examples', () {
    // Section 3.2.2: the input, written with escapes and loose numbers.
    const input = r'''
      {
        "numbers": [333333333.33333329, 1E30, 4.50,
                    2e-3, 0.000000000000000000000000001],
        "string": "\u20ac$\u000F\u000aA'\u0042\u0022\u005c\\\"\/",
        "literals": [null, true, false]
      }''';

    test('3.2.3: canonical form of the sample', () {
      expect(
        canonicalJson(jsonDecode(input)),
        r'''{"literals":[null,true,false],"numbers":[333333333.3333333,1e+30,4.5,0.002,1e-27],"string":"€$\u000f\nA'B\"\\\\\"/"}''',
      );
    });

    test('3.2.4: UTF-8 bytes of the sample', () {
      const hex =
          '7b 22 6c 69 74 65 72 61 6c 73 22 3a 5b 6e 75 6c 6c 2c 74 72 '
          '75 65 2c 66 61 6c 73 65 5d 2c 22 6e 75 6d 62 65 72 73 22 3a '
          '5b 33 33 33 33 33 33 33 33 33 2e 33 33 33 33 33 33 33 2c 31 '
          '65 2b 33 30 2c 34 2e 35 2c 30 2e 30 30 32 2c 31 65 2d 32 37 '
          '5d 2c 22 73 74 72 69 6e 67 22 3a 22 e2 82 ac 24 5c 75 30 30 '
          '30 66 5c 6e 41 27 42 5c 22 5c 5c 5c 5c 5c 22 2f 22 7d';
      final expected = hex.split(' ').map((b) => int.parse(b, radix: 16));
      expect(canonicalJsonBytes(jsonDecode(input)), expected);
    });

    test('3.2.3: properties sorted by UTF-16 code unit', () {
      const sortInput = r'''
        {
          "\u20ac": "Euro Sign",
          "\r": "Carriage Return",
          "\ufb33": "Hebrew Letter Dalet With Dagesh",
          "1": "One",
          "\ud83d\ude00": "Emoji: Grinning Face",
          "\u0080": "Control",
          "\u00f6": "Latin Small Letter O With Diaeresis"
        }''';
      final sorted = jsonDecode(
        canonicalJson(jsonDecode(sortInput)),
      ) as Map<String, Object?>;
      expect(sorted.values, [
        'Carriage Return',
        'One',
        'Control',
        'Latin Small Letter O With Diaeresis',
        'Euro Sign',
        'Emoji: Grinning Face',
        'Hebrew Letter Dalet With Dagesh',
      ]);
    });

    group('Appendix B: numbers', () {
      const samples = {
        '0000000000000000': '0',
        '8000000000000000': '0',
        '0000000000000001': '5e-324',
        '8000000000000001': '-5e-324',
        '7fefffffffffffff': '1.7976931348623157e+308',
        'ffefffffffffffff': '-1.7976931348623157e+308',
        '4340000000000000': '9007199254740992',
        'c340000000000000': '-9007199254740992',
        '4430000000000000': '295147905179352830000',
        '44b52d02c7e14af5': '9.999999999999997e+22',
        '44b52d02c7e14af6': '1e+23',
        '44b52d02c7e14af7': '1.0000000000000001e+23',
        '444b1ae4d6e2ef4e': '999999999999999700000',
        '444b1ae4d6e2ef4f': '999999999999999900000',
        '444b1ae4d6e2ef50': '1e+21',
        '3eb0c6f7a0b5ed8c': '9.999999999999997e-7',
        '3eb0c6f7a0b5ed8d': '0.000001',
        '41b3de4355555553': '333333333.3333332',
        '41b3de4355555554': '333333333.33333325',
        '41b3de4355555555': '333333333.3333333',
        '41b3de4355555556': '333333333.3333334',
        '41b3de4355555557': '333333333.33333343',
        'becbf647612f3696': '-0.0000033333333333333333',
        '43143ff3c1cb0959': '1424953923781206.2',
      };
      samples.forEach((bits, expected) {
        test('$bits → $expected', () {
          expect(canonicalJson(fromBits(bits)), expected);
        });
      });

      test('NaN and Infinity are rejected', () {
        for (final bits in ['7fffffffffffffff', '7ff0000000000000']) {
          expect(
            () => canonicalJson(fromBits(bits)),
            throwsA(isA<CanonicalJsonException>()),
          );
        }
        expect(
          () => canonicalJson(double.negativeInfinity),
          throwsA(isA<CanonicalJsonException>()),
        );
      });
    });
  });

  group('numbers as jsonDecode gives them', () {
    test('integers print as written', () {
      expect(
        canonicalJson(jsonDecode('[0, -0, 7, -42, 1048576]')),
        '[0,0,7,-42,1048576]',
      );
    });

    test('integral doubles drop the ".0"', () {
      expect(
        canonicalJson(jsonDecode('[1.0, -2.50, 1e2, 4.0e0]')),
        '[1,-2.5,100,4]',
      );
    });

    test(
      'integers beyond 2^53 are rounded as a double, as ECMAScript does',
      () {
        // 2^53 + 1 isn't a double; ECMAScript's JSON.parse reads it as 2^53.
        expect(canonicalJson(9007199254740993), '9007199254740992');
        expect(
          canonicalJson(jsonDecode('295147905179352825856')),
          '295147905179352830000',
        );
      },
    );
  });

  group('strings', () {
    test('control characters: short escapes, else lowercase \\u00xx', () {
      expect(
        canonicalJson('\b\t\n\f\r\u0000\u001f\u000b'),
        r'"\b\t\n\f\r\u0000\u001f\u000b"',
      );
    });

    test('only " and \\ are escaped among printable characters', () {
      expect(canonicalJson('a"b\\c/d\u007f€😀'), '"a\\"b\\\\c/d\u007f€😀"');
    });

    test('lone surrogates are rejected', () {
      for (final s in ['\ud800', 'a\udc00b', '\ud83d', '\ude00\ud83d']) {
        expect(
          () => canonicalJson(s),
          throwsA(isA<CanonicalJsonException>()),
          reason: s.codeUnits.toString(),
        );
      }
      expect(
        () => canonicalJson({'\ud800': 1}),
        throwsA(isA<CanonicalJsonException>()),
      );
    });
  });

  group('structure', () {
    test('no whitespace; nested objects sorted; array order kept', () {
      final value = jsonDecode('''
        { "b": [3, {"z": 1, "a": 2}, 1], "a": {"y": null, "x": true}, "": [] }
      ''');
      expect(
        canonicalJson(value),
        '{"":[],"a":{"x":true,"y":null},"b":[3,{"a":2,"z":1},1]}',
      );
    });

    test('empty containers', () {
      expect(canonicalJson(<String, Object?>{}), '{}');
      expect(canonicalJson(<Object?>[]), '[]');
    });

    test('non-JSON values and non-string keys are rejected', () {
      for (final bad in <Object?>[
        {1: 'x'},
        [DateTime(2026)],
        {'a': Object()},
      ]) {
        expect(
          () => canonicalJson(bad),
          throwsA(isA<CanonicalJsonException>()),
        );
      }
    });

    test('canonical output is a fixed point', () {
      final once = canonicalJson(
        jsonDecode('{"k": [1.50, "\\u00e9", {"b": 1, "a": [true]}]}'),
      );
      expect(canonicalJson(jsonDecode(once)), once);
    });
  });

  group('the Ansybl reference canonicalizer (schema/canonicalizer.js)', () {
    // Item signing data for 1.0 holds only strings, objects, arrays and the
    // integer size_in_bytes, where the reference matches RFC 8785 exactly.
    test('agrees on a typical 1.0 item signing object', () {
      final signingData = {
        'id': 'https://example.com/p/1',
        'url': 'https://example.com/p/1',
        'date_published': '2026-12-16T10:00:00Z',
        'content_markdown': 'Hello, "world"\n\n— with a tab\there',
        'attachments': [
          {
            'url': 'https://example.com/a.png',
            'mime_type': 'image/png',
            'size_in_bytes': 12345,
          },
        ],
      };
      expect(
        canonicalJson(signingData),
        '{"attachments":[{"mime_type":"image/png","size_in_bytes":12345,'
        '"url":"https://example.com/a.png"}],'
        r'"content_markdown":"Hello, \"world\"\n\n— with a tab\there",'
        '"date_published":"2026-12-16T10:00:00Z",'
        '"id":"https://example.com/p/1","url":"https://example.com/p/1"}',
      );
    });
  });
}
