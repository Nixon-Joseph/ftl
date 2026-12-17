import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/settings_store.dart';
import '../../providers.dart';
import '../item/item_details.dart' show formatBytes;

/// Settings (F13): **Load images** (D19) and the image cache.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late Future<int> _cacheSize = ref.read(imageStoreProvider).size();

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(loadImagesProvider).value ?? LoadImages.always;
    final theme = Theme.of(context);

    void set(LoadImages? value) {
      if (value != null) ref.read(settingsStoreProvider).setLoadImages(value);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Load images',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Loading an image tells the server it comes from that you are '
              'reading the item, and an image may come from a server other '
              "than the feed's. This covers images in items, image "
              'attachments and feed icons.',
              style: theme.textTheme.bodySmall,
            ),
          ),
          RadioGroup<LoadImages>(
            groupValue: mode,
            onChanged: set,
            child: const Column(
              children: [
                RadioListTile(value: LoadImages.always, title: Text('Always')),
                RadioListTile(
                  value: LoadImages.whenTapped,
                  title: Text('Only when tapped'),
                  subtitle: Text(
                    'Each image shows where it comes from until you tap it. '
                    'Images already on the phone still show.',
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          FutureBuilder<int>(
            future: _cacheSize,
            builder: (context, size) => ListTile(
              title: const Text('Saved images'),
              subtitle: Text(
                size.hasData
                    ? '${formatBytes(size.data!)} of up to 200 MB. The oldest '
                          'go first when it fills up.'
                    : 'Up to 200 MB. The oldest go first when it fills up.',
              ),
              trailing: TextButton(
                onPressed: size.data == 0
                    ? null
                    : () async {
                        await ref.read(imageStoreProvider).clear();
                        if (!mounted) return;
                        setState(() {
                          _cacheSize = ref.read(imageStoreProvider).size();
                        });
                      },
                child: const Text('Clear'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
