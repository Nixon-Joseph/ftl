import '../canonical_json.dart';
import '../crypto.dart';
import '../v1_0/check.dart' show SignatureStatus;

/// The bytes an Ansybl 1.1 signature covers: the object exactly as
/// published, every member included, minus `signature`, in canonical form
/// (ANSYBL-CORE §4.2). One rule for every signed 1.1 object.
///
/// Throws [CanonicalJsonException] for a value RFC 8785 can't canonicalize.
List<int> signingBytes11(Map<String, Object?> object) =>
    canonicalJsonBytes({...object}..remove('signature'));

/// Checks [object]'s `signature` against [key] by the one signing rule
/// (ANSYBL-CORE §4.2).
///
/// A missing or malformed signature, or an object that can't be
/// canonicalized, is [SignatureStatus.malformed], reported apart from a
/// signature that doesn't match (ANSYBL-CORE §3.1).
Future<SignatureStatus> verifyObject11(
  Map<String, Object?> object,
  Ed25519PublicKey key,
) async {
  final text = object['signature'];
  if (text is! String) return SignatureStatus.malformed;
  final Ed25519Signature signature;
  final List<int> message;
  try {
    signature = Ed25519Signature.parse(text);
    message = signingBytes11(object);
  } on MalformedValueException {
    return SignatureStatus.malformed;
  } on CanonicalJsonException {
    return SignatureStatus.malformed;
  }
  return await verifyEd25519(message, signature, key)
      ? SignatureStatus.valid
      : SignatureStatus.mismatch;
}
