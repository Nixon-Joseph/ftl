import '../canonical_json.dart';
import '../crypto.dart';
import '../model/feed.dart';
import '../model/item.dart';
import 'signing.dart';

/// Whether an item's signature matches.
enum SignatureStatus {
  /// The signature matches [ItemCheck.key].
  valid,

  /// Well formed, but doesn't match: the item may have been changed since it
  /// was signed (D10).
  mismatch,

  /// Couldn't be checked: no signature, a malformed key or signature, or
  /// signing data the reference code couldn't build. A publisher's mistake,
  /// not evidence of tampering (F7).
  malformed,
}

/// The result of checking one item.
///
/// Which label the person sees (verified, unknown key, ...) is up to the
/// app, which knows the keys of followed feeds (D12). For a feed of a newer
/// 1.x, the app shows a mismatch as "couldn't be checked" (D9).
final class ItemCheck {
  const ItemCheck({
    required this.status,
    required this.keyFromItem,
    this.key,
    this.problem,
  });

  final SignatureStatus status;

  /// The key the item was checked against, if it's well formed. For a valid
  /// item, the key that signed it.
  final Ed25519PublicKey? key;

  /// Whether that key came from the item's own `author`, which proves the
  /// item intact but not who wrote it, unless FTL already knows the key
  /// (D12).
  final bool keyFromItem;

  /// Why the item couldn't be checked, when [status] is `malformed`.
  final String? problem;

  @override
  String toString() =>
      'ItemCheck($status, key: $key, keyFromItem: $keyFromItem'
      '${problem == null ? '' : ', problem: $problem'})';
}

/// Checks every item of [feed], in order.
Future<List<ItemCheck>> checkFeed10(Feed feed) => Future.wait([
  for (final item in feed.items)
    checkItem10(item, feedKey: feed.author.publicKey),
]);

/// Checks one item, as the reference code does: against its own author's key
/// if it has a (truthy) `author`, otherwise against [feedKey].
Future<ItemCheck> checkItem10(
  Item item, {
  required Ed25519PublicKey? feedKey,
}) async {
  final raw = item.raw;
  final ownAuthor = raw['author'];
  final keyFromItem = jsTruthy(ownAuthor);

  ItemCheck malformed(String problem, [Ed25519PublicKey? key]) => ItemCheck(
    status: SignatureStatus.malformed,
    key: key,
    keyFromItem: keyFromItem,
    problem: problem,
  );

  final Ed25519PublicKey key;
  if (keyFromItem) {
    if (ownAuthor is! Map) {
      return malformed("The item's author is not an object");
    }
    final keyText = ownAuthor['public_key'];
    if (keyText is! String) {
      return malformed("The item's author has no public key");
    }
    try {
      key = Ed25519PublicKey.parse(keyText);
    } on MalformedValueException catch (e) {
      return malformed(e.message);
    }
  } else {
    if (feedKey == null) {
      return malformed("The feed's public key is not valid");
    }
    key = feedKey;
  }

  final signatureText = raw['signature'];
  if (signatureText is! String) {
    return malformed('The item has no signature', key);
  }
  final Ed25519Signature signature;
  try {
    signature = Ed25519Signature.parse(signatureText);
  } on MalformedValueException catch (e) {
    return malformed(e.message, key);
  }

  final List<int> message;
  try {
    message = canonicalJsonBytes(itemSigningData10(raw));
  } on SigningDataException catch (e) {
    return malformed(e.message, key);
  } on CanonicalJsonException catch (e) {
    return malformed(e.message, key);
  }

  final valid = await verifyEd25519(message, signature, key);
  return ItemCheck(
    status: valid ? SignatureStatus.valid : SignatureStatus.mismatch,
    key: key,
    keyFromItem: keyFromItem,
  );
}
