import 'package:ansybl/ansybl.dart';
import 'package:test/test.dart';

/// Values from the 1.1 spec's `examples/1.1/test-vectors.json` (D41): the
/// RFC 8032 §7.1 TEST 1 key and its fingerprint.
void main() {
  test('fingerprint: BLAKE3-256 of the raw key (ANSYBL-CORE §4.4)', () {
    final key = Ed25519PublicKey.parse(
      'ed25519:11qYAYKxCrfVS/7TyWQHOg7hcvPapiMlrwIaaPcHURo=',
    );
    expect(
      key.fingerprint,
      'b3:6c31041268f471609c79f5f2dbcc38e4a4ab2f4d416109a4e09fcf50fd0f0062',
    );
  });
}
