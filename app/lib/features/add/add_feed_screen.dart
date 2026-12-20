import 'package:ansybl/ansybl.dart' show Support;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../sync/list_follower.dart';
import '../../trust/integrity.dart';
import '../../trust/labels.dart';
import '../common/feed_icon.dart';
import '../common/time_ago.dart';
import 'add_feed_controller.dart';
import 'feed_address.dart';
import '../common/version_messages.dart';

/// Add feed (F1): type, paste or share an address, see a preview, follow.
class AddFeedScreen extends ConsumerStatefulWidget {
  const AddFeedScreen({super.key, this.initialAddress});

  /// An address shared to FTL: filled in and previewed straight away.
  final String? initialAddress;

  @override
  ConsumerState<AddFeedScreen> createState() => _AddFeedScreenState();
}

class _AddFeedScreenState extends ConsumerState<AddFeedScreen> {
  late final _field = TextEditingController(text: widget.initialAddress);
  bool _clipboardHasText = false;

  @override
  void initState() {
    super.initState();
    // Whether there's text to offer. This doesn't read the clipboard, so
    // Android shows no "pasted" notice; the text is read only on tap.
    Clipboard.hasStrings().then((has) {
      if (mounted) setState(() => _clipboardHasText = has);
    });
    if (widget.initialAddress case final address?) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _preview(address));
    }
  }

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _preview([String? text]) {
    FocusScope.of(context).unfocus();
    ref.read(addFeedProvider.notifier).preview(text ?? _field.text);
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final address = firstAddressIn(data?.text ?? '');
    if (!mounted) return;
    if (address == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("The clipboard doesn't hold an address.")),
      );
      return;
    }
    _field.text = address;
    _preview(address);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addFeedProvider);
    ref.listen(addFeedProvider, (_, next) {
      if (next is AddFollowed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              next.feedId < 0
                  ? 'Subscribed to ${next.title}'
                  : 'Following ${next.title}',
            ),
          ),
        );
        context.pop();
      }
    });
    final busy =
        state is AddLoading ||
        state is AddFollowing ||
        (state is AddListPreview && state.busy);

    return Scaffold(
      appBar: AppBar(title: const Text('Add feed')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _field,
            autofocus: widget.initialAddress == null,
            enabled: !busy,
            keyboardType: TextInputType.url,
            autocorrect: false,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _preview(),
            onChanged: (_) {
              if (ref.read(addFeedProvider) is! AddIdle) {
                ref.read(addFeedProvider.notifier).clear();
              }
            },
            decoration: InputDecoration(
              labelText: "Feed's address",
              hintText: 'https://example.com/feed.ansybl',
              border: const OutlineInputBorder(),
              suffixIcon: _clipboardHasText && !busy
                  ? IconButton(
                      tooltip: 'Paste',
                      icon: const Icon(Icons.content_paste),
                      onPressed: _paste,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.tonal(
              onPressed: busy ? null : _preview,
              child: const Text('Preview'),
            ),
          ),
          const SizedBox(height: 16),
          switch (state) {
            AddIdle() => const _Hint(),
            AddLoading() => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
            AddProblem(:final message) => _Problem(message: message),
            AddAlreadyFollowing(:final feed) => _Notice(
              icon: Icons.check_circle_outline,
              text:
                  'You already follow '
                  '${feed.title.isEmpty ? Uri.parse(feed.url).host : feed.title}.',
              action: TextButton(
                onPressed: () => context.pop(),
                child: const Text('Show my feeds'),
              ),
            ),
            AddPreview(:final preview) => _PreviewCard(
              preview: preview,
              onFollow: () => ref.read(addFeedProvider.notifier).follow(),
            ),
            AddFollowing(:final preview) => _PreviewCard(preview: preview),
            AddListPreview() => _ListCard(state: state),
            AddFollowed() => const SizedBox.shrink(),
          },
        ],
      ),
    );
  }
}

/// A feed list (D42): what it is, **Subscribe**, and each source with its
/// own **Follow**, as a directory. An unlisted list's address is never
/// shown, and it's never called private (ANSYBL-LIST §3.2).
class _ListCard extends ConsumerWidget {
  const _ListCard({required this.state});

  final AddListPreview state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final check = state.read.check;
    final controller = ref.read(addFeedProvider.notifier);
    final n = check.sources.length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(check.title ?? 'Feed list', style: theme.textTheme.titleLarge),
            Text(
              'Feed list · $n ${n == 1 ? 'feed' : 'feeds'}'
              '${check.unlisted ? ' · unlisted: shared by link' : ''}',
              style: theme.textTheme.bodySmall,
            ),
            if (check.description case final d? when d.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(d),
            ],
            const SizedBox(height: 8),
            Text(
              'Subscribe to read them all as one feed, kept in step as the '
              'list changes, or follow feeds one by one.',
              style: theme.textTheme.bodySmall,
            ),
            for (final (i, source) in check.sources.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(source.title ?? Uri.parse(source.feedRoot).host),
                subtitle: Text(switch (state.sources[i]) {
                  SourceResult.followed => 'Following',
                  SourceResult.alreadyFollowed => 'You already follow it',
                  SourceResult.notTheSource =>
                    "Its address serves another identity than the list "
                        "names, so FTL won't follow it",
                  SourceResult.unreadable => "Couldn't be read",
                  null => Uri.parse(source.feedRoot).host,
                }),
                trailing: switch (state.sources) {
                  final s when !s.containsKey(i) => TextButton(
                    onPressed: state.busy
                        ? null
                        : () => controller.followSource(i),
                    child: const Text('Follow'),
                  ),
                  final s when s[i] == null => const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  _ => null,
                },
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: state.busy ? null : controller.subscribe,
                child: state.busy
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Subscribe'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint();

  @override
  Widget build(BuildContext context) => Text(
    "Paste the address of an Ansybl feed, or share a link to FTL from your "
    "browser. You'll see the feed before you follow it.",
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
  );
}

class _Problem extends StatelessWidget {
  const _Problem({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error_outline, color: scheme.onErrorContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(color: scheme.onErrorContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text, this.action});
  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon),
              const SizedBox(width: 12),
              Expanded(child: Text(text)),
            ],
          ),
          if (action case final action?)
            Align(alignment: Alignment.centerRight, child: action),
        ],
      ),
    ),
  );
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.preview, this.onFollow});

  final FeedPreview preview;

  /// Null while following.
  final VoidCallback? onFollow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final feed = preview.feed;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final version =
        preview.version.declared?.toString() ??
        preview.version.declaredText ??
        '1.0';
    final newest = preview.newestItem;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                FeedIcon(title: preview.title, iconUrl: feed?.icon, size: 48),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(preview.title, style: theme.textTheme.titleLarge),
                      if (feed != null && feed.author.name.isNotEmpty)
                        Text('by ${feed.author.name}', style: muted),
                    ],
                  ),
                ),
              ],
            ),
            if (feed?.description case final d? when d.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(d.trim()),
            ],
            const SizedBox(height: 12),
            Text(
              [
                'Ansybl $version',
                if (feed != null)
                  '${feed.items.length} '
                      '${feed.items.length == 1 ? 'item' : 'items'}',
              ].join(' · '),
              style: muted,
            ),
            if (newest != null) ...[
              const SizedBox(height: 4),
              Text(
                [
                  'Newest: ${newest.title ?? newest.summary ?? newest.id}',
                  if (newest.published case final p?)
                    timeAgo(context, p, DateTime.now()),
                ].join(' · '),
                style: muted,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            if (!preview.readable)
              _Line(
                icon: Icons.update,
                text:
                    '${noSupportMessage(preview.version.declaredText)} '
                    'You can follow it now.',
              )
            else ...[
              if (preview.feedProblems11.isNotEmpty)
                _Line(
                  icon: Icons.warning_amber,
                  text: historyWarning(preview.feedProblems11),
                ),
              if (preview.version.support == Support.partial)
                _Line(
                  icon: Icons.info_outline,
                  text: partialSupportMessage(preview.version.declaredText),
                ),
              for (final label in ItemLabel.values)
                if (preview.labels[label] case final n? when n > 0)
                  _LabelLine(label: label, count: n),
              if (feed!.notes.isNotEmpty)
                _Line(
                  icon: Icons.info_outline,
                  text:
                      '${feed.notes.length} '
                      "${feed.notes.length == 1 ? 'part' : 'parts'} of this "
                      "feed don't follow the format; FTL reads around them.",
                ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: onFollow,
                child: onFollow == null
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Follow'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelLine extends StatelessWidget {
  const _LabelLine({required this.label, required this.count});
  final ItemLabel label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final one = count == 1;
    return switch (label) {
      ItemLabel.verified => _Line(
        icon: Icons.verified_outlined,
        color: scheme.primary,
        text: '$count ${one ? 'item is' : 'items are'} signed by this feed',
      ),
      ItemLabel.unknownKey => _Line(
        icon: Icons.help_outline,
        text:
            "$count ${one ? 'item is' : 'items are'} signed by a key FTL "
            "doesn't recognise: intact, but who wrote "
            "${one ? 'it' : 'them'} isn't confirmed",
      ),
      ItemLabel.mismatch => _Line(
        icon: Icons.gpp_bad_outlined,
        color: scheme.error,
        text:
            "$count ${one ? "item doesn't" : "items don't"} match "
            "${one ? 'its signature' : 'their signatures'}",
      ),
      ItemLabel.unchecked => _Line(
        icon: Icons.warning_amber_outlined,
        color: scheme.error,
        text: "$count ${one ? 'item' : 'items'} can't be checked",
      ),
    };
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, this.color});
  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(text)),
      ],
    ),
  );
}
