import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../providers.dart';

/// Opens [uri] in the browser after showing its address, so a link can't
/// hide where it goes (F8). Only http and https addresses open.
Future<void> confirmAndOpen(
  BuildContext context,
  WidgetRef ref,
  Uri uri,
) async {
  final messenger = ScaffoldMessenger.of(context);
  if (!(uri.isScheme('https') || uri.isScheme('http')) || !uri.hasAuthority) {
    messenger.showSnackBar(
      const SnackBar(content: Text('FTL only opens web addresses')),
    );
    return;
  }
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: const Text('Open in your browser?'),
      content: SelectableText('$uri'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialog).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialog).pop(true),
          child: const Text('Open'),
        ),
      ],
    ),
  );
  if (ok != true) return;
  if (!await ref.read(linkOpenerProvider)(uri)) {
    messenger.showSnackBar(
      const SnackBar(content: Text("Couldn't open the browser")),
    );
  }
}
