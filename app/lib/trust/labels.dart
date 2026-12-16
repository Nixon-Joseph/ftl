import 'package:ansybl/ansybl.dart' show SignatureStatus;

/// What FTL tells the person about an item's signature (D12, D16).
enum ItemLabel {
  /// Matches the feed's trusted key, or a key of a feed the person follows.
  verified,

  /// Matches, but the key is one FTL doesn't recognise: the item is intact,
  /// but who wrote it isn't confirmed.
  unknownKey,

  /// Doesn't match: changed after signing, or signed with another key.
  mismatch,

  /// Couldn't be checked: no signature or key, or one that's malformed.
  unchecked,
}

/// The label for one item, from its check and the keys FTL trusts.
///
/// [trustedKeys] holds the feed's own trusted key and the trusted keys of
/// every followed feed, as `ed25519:<base64>`.
ItemLabel labelFor({
  required SignatureStatus status,
  required String? signedBy,
  required Set<String> trustedKeys,
}) => switch (status) {
  SignatureStatus.malformed => ItemLabel.unchecked,
  SignatureStatus.mismatch => ItemLabel.mismatch,
  SignatureStatus.valid =>
    signedBy != null && trustedKeys.contains(signedBy)
        ? ItemLabel.verified
        : ItemLabel.unknownKey,
};
