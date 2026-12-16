import 'package:material_ui/material_ui.dart';

/// A short, relative form of [time]: "Just now", "5 min ago", "3 h ago",
/// "Yesterday", "4 days ago", then the date. With [midSentence], "just now"
/// and "yesterday" start in lower case.
String timeAgo(
  BuildContext context,
  DateTime time,
  DateTime now, {
  bool midSentence = false,
}) {
  final local = time.toLocal();
  final diff = now.difference(local);
  if (diff.inMinutes < 1) return midSentence ? 'just now' : 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
  if (diff.inHours < 24) return '${diff.inHours} h ago';
  final days = DateUtils.dateOnly(now.toLocal())
      .difference(DateUtils.dateOnly(local))
      .inDays;
  if (days <= 1) return midSentence ? 'yesterday' : 'Yesterday';
  if (days < 7) return '$days days ago';
  return MaterialLocalizations.of(context).formatMediumDate(local);
}
