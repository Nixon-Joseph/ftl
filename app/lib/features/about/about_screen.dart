import 'package:ansybl/ansybl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../providers.dart';

/// Where FTL's source code lives.
final repositoryUrl = Uri.parse('https://github.com/Nixon-Joseph/ftl');

/// About FTL (F13): version, Ansybl versions read, licences and source.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final version = ref.watch(packageInfoProvider).value?.version;

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FTL', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text(
                  "Follow anyone's Ansybl feed, check that it's really "
                  'theirs, and read it on your phone.',
                ),
                const SizedBox(height: 8),
                Text(
                  'FTL means faster than light, after the ansible: the '
                  'faster-than-light communicator of science fiction that '
                  'gave Ansybl its name.',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          ListTile(
            title: const Text('Version'),
            subtitle: Text(version ?? '…'),
          ),
          ListTile(
            title: const Text('Reads Ansybl'),
            subtitle: Text(
              supportedVersions.isEmpty
                  ? 'No versions yet'
                  : supportedVersions.join(', '),
            ),
          ),
          const ListTile(
            title: Text('Licence'),
            subtitle: Text('MIT: free and open source'),
          ),
          ListTile(
            title: const Text('Source code'),
            subtitle: Text('${repositoryUrl.host}${repositoryUrl.path}'),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => _openRepository(context),
          ),
          ListTile(
            title: const Text('Open-source licences'),
            subtitle: const Text('The packages FTL is built with'),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'FTL',
              applicationVersion: version,
              applicationLegalese: '© 2026 Joseph Nixon · MIT licence',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openRepository(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(
      repositoryUrl,
      mode: LaunchMode.externalApplication,
    );
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text("Couldn't open the browser")),
      );
    }
  }
}
