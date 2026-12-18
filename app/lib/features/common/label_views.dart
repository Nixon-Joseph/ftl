import 'package:material_ui/material_ui.dart';

import '../../trust/labels.dart';

/// How each label looks and reads (F7).
extension LabelLook on ItemLabel {
  IconData get icon => switch (this) {
    ItemLabel.verified => Icons.verified_outlined,
    ItemLabel.unknownKey => Icons.help_outline,
    ItemLabel.mismatch => Icons.gpp_bad_outlined,
    ItemLabel.unchecked => Icons.warning_amber_outlined,
  };

  Color color(ColorScheme scheme) => switch (this) {
    ItemLabel.verified => scheme.primary,
    ItemLabel.unknownKey => scheme.onSurfaceVariant,
    ItemLabel.mismatch || ItemLabel.unchecked => scheme.error,
  };

  /// Short, for lists and TalkBack.
  String get short => switch (this) {
    ItemLabel.verified => 'Verified',
    ItemLabel.unknownKey => "Signed by a key FTL doesn't recognise",
    ItemLabel.mismatch => "Signature doesn't match",
    ItemLabel.unchecked => "Couldn't be checked",
  };

  /// What it means, on the item.
  String get explanation => switch (this) {
    ItemLabel.verified =>
      'Signed with the key of a feed you follow: it comes from who it says '
          'and is unchanged since it was published.',
    ItemLabel.unknownKey =>
      'The item is intact, but the key that signed it belongs to no feed you '
          "follow, so who wrote it isn't confirmed. Following that author's "
          'feed makes it verified.',
    ItemLabel.mismatch =>
      "The signature doesn't match: this item may have been changed since "
          'it was published.',
    ItemLabel.unchecked =>
      "This item's signature is missing or not well formed, so FTL can't "
          'check it. That is usually a mistake by the publisher.',
  };
}

/// The label as a small mark in a list, said in full by TalkBack.
class LabelMark extends StatelessWidget {
  const LabelMark(this.label, {super.key});

  final ItemLabel label;

  @override
  Widget build(BuildContext context) => Icon(
    label.icon,
    size: 16,
    color: label.color(Theme.of(context).colorScheme),
    semanticLabel: label.short,
  );
}

/// The label on the item screen, with what it means.
class LabelBanner extends StatelessWidget {
  const LabelBanner(this.label, {super.key, this.checkProblem});

  final ItemLabel label;

  /// Why it couldn't be checked, from the checker.
  final String? checkProblem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final warning = label == ItemLabel.mismatch || label == ItemLabel.unchecked;
    final problem = checkProblem?.trim() ?? '';
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: warning
              ? scheme.errorContainer
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              label.icon,
              color: warning ? scheme.onErrorContainer : label.color(scheme),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.short,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: warning ? scheme.onErrorContainer : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label == ItemLabel.unchecked && problem.isNotEmpty
                        ? '${label.explanation} ($problem)'
                        : label.explanation,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: warning ? scheme.onErrorContainer : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
