import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart' as c;
import 'package:hashlib/hashlib.dart' show blake3;

/// The prefix Ansybl puts before Ed25519 keys and signatures.
const ed25519Prefix = 'ed25519:';

/// A key, signature or other encoded value that isn't well formed.
///
/// A malformed value is reported as such, never as a signature that doesn't
/// match: the publisher made a mistake, nobody changed the content.
class MalformedValueException implements Exception {
  const MalformedValueException(this.message);

  final String message;

  @override
  String toString() => 'MalformedValueException: $message';
}

/// Decodes standard base64 (RFC 4648 section 4) strictly: the `+/` alphabet,
/// `=` padding to a multiple of four, no whitespace, and zero padding bits.
///
/// Node's `Buffer.from(…, 'base64')` accepts much more (URL-safe characters,
/// missing padding, whitespace); the Ansybl schema allows only this form, and
/// anything else is a [MalformedValueException].
Uint8List decodeStrictBase64(String text) {
  if (text.length % 4 != 0 || !_strictBase64.hasMatch(text)) {
    throw MalformedValueException('Not standard base64: "$text"');
  }
  final Uint8List bytes;
  try {
    bytes = base64.decode(text);
  } on FormatException {
    // Dart's decoder rejects some non-zero padding bits itself.
    throw MalformedValueException('Not canonical base64: "$text"');
  }
  // Rejects any other non-zero padding bits: one spelling for each value.
  if (base64.encode(bytes) != text) {
    throw MalformedValueException('Not canonical base64: "$text"');
  }
  return bytes;
}

final _strictBase64 = RegExp(
  r'^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$',
);

Uint8List _decodePrefixed(String text, String what, int length) {
  if (!text.startsWith(ed25519Prefix)) {
    throw MalformedValueException(
      '$what must start with "$ed25519Prefix": "$text"',
    );
  }
  final bytes = decodeStrictBase64(text.substring(ed25519Prefix.length));
  if (bytes.length != length) {
    throw MalformedValueException(
      '$what must be $length bytes, not ${bytes.length}: "$text"',
    );
  }
  return bytes;
}

/// An Ed25519 public key, written `ed25519:<base64 of 32 bytes>`.
///
/// Two keys are equal when their bytes are, so a key can be looked up among
/// the keys of followed feeds (D12).
/// The prefix of a BLAKE3-256 hash.
const blake3Prefix = 'b3:';

final class Ed25519PublicKey {
  Ed25519PublicKey._(this.bytes)
    : encoded = '$ed25519Prefix${base64.encode(bytes)}';

  /// Parses `ed25519:<base64>`; throws [MalformedValueException] otherwise.
  factory Ed25519PublicKey.parse(String text) =>
      Ed25519PublicKey._(_decodePrefixed(text, 'A public key', 32));

  /// The 32 raw key bytes.
  final Uint8List bytes;

  /// The key as Ansybl writes it: `ed25519:<base64>`.
  final String encoded;

  /// The identity's fingerprint: BLAKE3-256 of the 32 raw key bytes,
  /// `b3:` + 64 lowercase hex digits (ANSYBL-CORE §4.4). A 1.0 feed's key
  /// keeps this fingerprint when it moves to 1.1.
  String get fingerprint => '$blake3Prefix${blake3.convert(bytes).hex()}';

  @override
  bool operator ==(Object other) =>
      other is Ed25519PublicKey && other.encoded == encoded;

  @override
  int get hashCode => encoded.hashCode;

  @override
  String toString() => encoded;
}

/// An Ed25519 signature, written `ed25519:<base64 of 64 bytes>`.
final class Ed25519Signature {
  Ed25519Signature._(this.bytes);

  /// Parses `ed25519:<base64>`; throws [MalformedValueException] otherwise.
  factory Ed25519Signature.parse(String text) =>
      Ed25519Signature._(_decodePrefixed(text, 'A signature', 64));

  /// The 64 raw signature bytes.
  final Uint8List bytes;

  @override
  String toString() => '$ed25519Prefix${base64.encode(bytes)}';
}

final _ed25519 = c.Ed25519();

/// Whether [signature] is [key]'s Ed25519 signature of [message] (RFC 8032).
///
/// Any failure, including a key that isn't a valid curve point, counts as
/// not matching.
Future<bool> verifyEd25519(
  List<int> message,
  Ed25519Signature signature,
  Ed25519PublicKey key,
) async {
  try {
    return await _ed25519.verify(
      message,
      signature: c.Signature(
        signature.bytes,
        publicKey: c.SimplePublicKey(key.bytes, type: c.KeyPairType.ed25519),
      ),
    );
  } on Object {
    return false;
  }
}
