import 'dart:convert';

/// Canonical JSON as defined by RFC 8785 (the JSON Canonicalization Scheme),
/// the form Ansybl signs.
///
/// Takes the values `jsonDecode` produces: `null`, `bool`, `num`, `String`,
/// `List` and `Map` with `String` keys. Object properties are sorted by
/// UTF-16 code unit, nothing is indented, strings escape only `"`, `\` and
/// control characters, and numbers are written as ECMAScript writes them.
///
/// Throws [CanonicalJsonException] for what RFC 8785 forbids: NaN, infinity,
/// lone surrogates, non-`String` keys and values that aren't JSON.
///
/// Numbers rely on the Dart VM's `double.toString`, which uses the same
/// shortest round-trip digits and the same switch to exponent form as
/// ECMAScript. This package runs on the VM only (no Flutter web).
String canonicalJson(Object? value) {
  final out = StringBuffer();
  _write(value, out);
  return out.toString();
}

/// [canonicalJson] encoded as UTF-8: the bytes a signature covers.
List<int> canonicalJsonBytes(Object? value) =>
    utf8.encode(canonicalJson(value));

/// A value that RFC 8785 can't canonicalize.
class CanonicalJsonException implements Exception {
  const CanonicalJsonException(this.message);

  final String message;

  @override
  String toString() => 'CanonicalJsonException: $message';
}

void _write(Object? value, StringBuffer out) {
  switch (value) {
    case null:
      out.write('null');
    case bool b:
      out.write(b ? 'true' : 'false');
    case num n:
      out.write(_number(n));
    case String s:
      _string(s, out);
    case List<Object?> list:
      out.write('[');
      for (var i = 0; i < list.length; i++) {
        if (i > 0) out.write(',');
        _write(list[i], out);
      }
      out.write(']');
    case Map<Object?, Object?> map:
      final keys = <String>[];
      for (final key in map.keys) {
        if (key is! String) {
          throw CanonicalJsonException('Object key is not a string: $key');
        }
        keys.add(key);
      }
      // String.compareTo compares UTF-16 code units, as RFC 8785 requires.
      keys.sort();
      out.write('{');
      for (var i = 0; i < keys.length; i++) {
        if (i > 0) out.write(',');
        _string(keys[i], out);
        out.write(':');
        _write(map[keys[i]], out);
      }
      out.write('}');
    default:
      throw CanonicalJsonException('Not a JSON value: ${value.runtimeType}');
  }
}

/// Largest integer every IEEE 754 double can hold exactly: 2^53.
const _maxExactInt = 9007199254740992;

String _number(num n) {
  // JSON numbers are IEEE 754 doubles in RFC 8785. Integers a double holds
  // exactly print as they are; larger ones are rounded to a double first, as
  // an ECMAScript parser would have done.
  if (n is int && n.abs() <= _maxExactInt) return n.toString();

  final d = n.toDouble();
  if (d.isNaN || d.isInfinite) {
    throw CanonicalJsonException('Not a finite number: $n');
  }
  if (d == 0) return '0'; // Also -0.
  final s = d.toString();
  // Dart writes integral doubles as "4.0"; ECMAScript writes "4".
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

void _string(String s, StringBuffer out) {
  out.write('"');
  for (var i = 0; i < s.length; i++) {
    final c = s.codeUnitAt(i);
    switch (c) {
      case 0x22:
        out.write(r'\"');
      case 0x5C:
        out.write(r'\\');
      case 0x08:
        out.write(r'\b');
      case 0x09:
        out.write(r'\t');
      case 0x0A:
        out.write(r'\n');
      case 0x0C:
        out.write(r'\f');
      case 0x0D:
        out.write(r'\r');
      case < 0x20:
        out.write(r'\u');
        out.write(c.toRadixString(16).padLeft(4, '0'));
      case >= 0xD800 && <= 0xDBFF:
        // A high surrogate must be followed by a low one.
        final next = i + 1 < s.length ? s.codeUnitAt(i + 1) : -1;
        if (next < 0xDC00 || next > 0xDFFF) {
          throw CanonicalJsonException(
            'Lone surrogate U+${c.toRadixString(16).toUpperCase()} in string',
          );
        }
        out.writeCharCode(c);
        out.writeCharCode(next);
        i++;
      case >= 0xDC00 && <= 0xDFFF:
        throw CanonicalJsonException(
          'Lone surrogate U+${c.toRadixString(16).toUpperCase()} in string',
        );
      default:
        out.writeCharCode(c);
    }
  }
  out.write('"');
}
