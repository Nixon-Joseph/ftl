import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';

/// A key shortened for people: `ed25519:A6EHv/PO…`.
String shortKey(String key) {
  final colon = key.indexOf(':');
  final body = colon < 0 ? key : key.substring(colon + 1);
  final kind = colon < 0 ? '' : key.substring(0, colon + 1);
  return body.length <= 12 ? key : '$kind${body.substring(0, 12)}…';
}

/// Asks before **Trust the new key**, then trusts it (D16). Ansybl 1.0 has
/// no signed key rotation, so the person is the only judge.
Future<void> confirmTrustNewKey(
  BuildContext context,
  WidgetRef ref, {
  required int feedId,
  required String feedTitle,
}) async {
  final store = ref.read(feedStoreProvider);
  final keys = await store.keysOf(feedId);
  final pending = keys.pending;
  if (pending == null || !context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) {
      final mono = Theme.of(dialog).textTheme.bodyMedium
          ?.copyWith(fontFamily: 'monospace');
      return AlertDialog(
        title: Text('Trust the new key for $feedTitle?'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "FTL can't tell a publisher changing keys from someone else "
                'taking over the feed. Trust it only if you know the '
                'publisher changed keys, for example because they said so '
                'on their site.',
              ),
              const SizedBox(height: 16),
              if (keys.trusted case final old?) ...[
                const Text('Old key'),
                SelectableText(shortKey(old), style: mono),
                const SizedBox(height: 8),
              ],
              const Text('New key'),
              SelectableText(shortKey(pending), style: mono),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialog).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialog).pop(true),
            child: const Text('Trust the new key'),
          ),
        ],
      );
    },
  );
  if (ok == true) await store.trustNewKey(feedId);
}
