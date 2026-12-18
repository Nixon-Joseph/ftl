import '../../sync/refresher.dart';

/// What a refresh of several feeds tells the user, or null when every feed
/// refreshed (F3, F10).
String? refreshMessage(Iterable<RefreshResult> results) {
  if (results.isNotEmpty && results.every((r) => r == RefreshResult.offline)) {
    return offlineMessage;
  }
  return switch (results.where((r) => r == RefreshResult.failed).length) {
    0 => null,
    1 => "1 feed couldn't be refreshed",
    final n => "$n feeds couldn't be refreshed",
  };
}

const offlineMessage =
    "You're offline. Everything already fetched can still be read.";
