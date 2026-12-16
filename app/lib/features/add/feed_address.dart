/// What a typed, pasted or shared feed address came to (F1).
sealed class AddressResult {
  const AddressResult();
}

final class AddressOk extends AddressResult {
  const AddressOk(this.url);
  final Uri url;
}

final class AddressRefused extends AddressResult {
  const AddressRefused(this.message);
  final String message;
}

/// Reads [input] as a feed address. Without a scheme, `https://` is assumed;
/// `http://` is refused with the reason (D15).
AddressResult parseFeedAddress(String input) {
  var text = input.trim();
  if (text.isEmpty) return const AddressRefused('Enter a feed address.');
  if (text.contains(RegExp(r'\s'))) {
    return const AddressRefused("A feed address can't contain spaces.");
  }
  if (!text.contains('://')) text = 'https://$text';

  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty) {
    return const AddressRefused("That doesn't look like a web address.");
  }
  switch (uri.scheme.toLowerCase()) {
    case 'https':
      return AddressOk(uri.removeFragment());
    case 'http':
      return const AddressRefused(
        'This address starts with http://. FTL only follows https:// feeds, '
        "which can't be changed or read on the way to your phone.",
      );
    default:
      return const AddressRefused(
        'FTL follows feeds at https:// addresses only.',
      );
  }
}

/// The first web address in shared text: browsers share a link alone, some
/// apps share "Title https://...". Null if there is none.
String? firstAddressIn(String text) {
  final match = RegExp(r'https?://\S+', caseSensitive: false).firstMatch(text);
  if (match == null) {
    final trimmed = text.trim();
    return trimmed.isEmpty || trimmed.contains(RegExp(r'\s')) ? null : trimmed;
  }
  // Trailing punctuation from a sentence isn't part of the address.
  return match.group(0)!.replaceFirst(RegExp(r'''[.,;:!?)\]'">]+$'''), '');
}
