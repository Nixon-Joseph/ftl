import 'package:ansybl/ansybl.dart' as a;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../providers.dart';
import '../../sync/list_follower.dart';
import '../../sync/loader.dart';
import '../../trust/integrity.dart';
import '../../trust/labels.dart';
import 'feed_address.dart';
import 'messages.dart';

/// Where adding a feed is (F1).
sealed class AddFeedState {
  const AddFeedState();
}

final class AddIdle extends AddFeedState {
  const AddIdle();
}

final class AddLoading extends AddFeedState {
  const AddLoading(this.url);
  final Uri url;
}

/// The address was refused, or the feed couldn't be fetched or read.
final class AddProblem extends AddFeedState {
  const AddProblem(this.message);
  final String message;
}

/// The feed is followed already: open it instead of adding it twice.
final class AddAlreadyFollowing extends AddFeedState {
  const AddAlreadyFollowing(this.feed);
  final Feed feed;
}

/// What the feed is, before anything is stored (D13).
final class AddPreview extends AddFeedState {
  const AddPreview(this.preview);
  final FeedPreview preview;
}

final class AddFollowing extends AddFeedState {
  const AddFollowing(this.preview);
  final FeedPreview preview;
}

/// A feed list (D42): subscribe to it whole, or follow its sources one by
/// one, as a directory.
final class AddListPreview extends AddFeedState {
  const AddListPreview(this.read, {this.sources = const {}, this.busy = false});

  final a.ListRead read;

  /// What following each source (by index) came to; absent: not tried,
  /// `null`: under way.
  final Map<int, SourceResult?> sources;

  /// Subscribing is under way.
  final bool busy;

  AddListPreview copyWith({Map<int, SourceResult?>? sources, bool? busy}) =>
      AddListPreview(
        read,
        sources: sources ?? this.sources,
        busy: busy ?? this.busy,
      );
}

final class AddFollowed extends AddFeedState {
  const AddFollowed({required this.feedId, required this.title});
  final int feedId;
  final String title;
}

/// A fetched feed, ready to show and follow.
final class FeedPreview {
  FeedPreview({
    required this.url,
    required this.version,
    this.fetch,
    this.read11,
    this.feed,
    this.checks = const [],
    this.labels = const {},
    this.keptFeedId,
  });

  /// The address to store: the end of any permanent redirects (F3).
  final Uri url;
  final a.VersionInfo version;

  /// The 1.0 document fetched, for its validators.
  final a.FetchOk? fetch;

  /// The 1.1 feed root read, to store as it is on follow (F5).
  final a.SyncChecked? read11;

  /// Null when the version can't be read yet (F6).
  final a.Feed? feed;
  final List<a.ItemCheck> checks;

  /// How many items get each label (D12).
  final Map<ItemLabel, int> labels;

  /// A feed kept for its starred items, joined up again on follow (D14).
  final int? keptFeedId;

  bool get readable => feed != null;

  /// What's wrong with a 1.1 feed's history as a whole (D10).
  List<FeedProblem> get feedProblems11 =>
      feedProblems(problemsOf(read11?.problems ?? const []));

  String get title {
    final title = feed?.title.trim() ?? '';
    return title.isNotEmpty ? title : url.host;
  }

  /// The newest item by its published date, else the first.
  a.Item? get newestItem {
    final items = feed?.items ?? const [];
    if (items.isEmpty) return null;
    return items.reduce((best, item) {
      final b = best.published, i = item.published;
      if (i == null) return best;
      if (b == null) return item;
      return i.isAfter(b) ? item : best;
    });
  }
}

final addFeedProvider =
    NotifierProvider.autoDispose<AddFeedController, AddFeedState>(
      AddFeedController.new,
    );

class AddFeedController extends Notifier<AddFeedState> {
  int _request = 0;

  @override
  AddFeedState build() => const AddIdle();

  /// Fetches [input] and shows what it is. Stores nothing.
  Future<void> preview(String input) async {
    final request = ++_request;
    try {
      await _preview(input, request);
    } on Object catch (e) {
      // A bug in FTL: say so, rather than load for ever.
      if (!ref.mounted || request != _request) return;
      state = AddProblem('Something went wrong in FTL reading this feed: $e');
    }
  }

  Future<void> _preview(String input, int request) async {
    final address = parseFeedAddress(input);
    final Uri url;
    switch (address) {
      case AddressRefused(:final message):
        state = AddProblem(message);
        return;
      case AddressOk():
        url = address.url;
    }

    final store = ref.read(feedStoreProvider);
    final known = await store.findByUrl([url]);
    if (request != _request) return;
    if (known != null && known.followed) {
      state = AddAlreadyFollowing(known);
      return;
    }

    state = AddLoading(url);
    final outcome = await ref.read(feedLoaderProvider).load(url);
    if (request != _request) return;

    switch (outcome) {
      case LoadFailed(:final failure):
        state = AddProblem(fetchFailureMessage(failure));
      case LoadedList(:final read):
        final problems = read.check.problems;
        state = problems.isEmpty
            ? AddListPreview(read)
            : AddProblem(
                "This feed list doesn't check out: ${problems.first.message}. "
                "FTL won't follow from it.",
              );
      case Loaded11(:final read, :final url):
        final match =
            await store.findByUrl({url}) ??
            await store.findByFingerprint(read.state.fingerprint);
        if (request != _request) return;
        if (match != null && match.followed) {
          state = AddAlreadyFollowing(match);
          return;
        }
        final shown = outcome.feed;
        if (shown == null) {
          final problems = read.problems;
          state = AddProblem(
            "This Ansybl 1.1 feed can't be read: "
            '${problems.isEmpty ? 'its manifest or key bundle is missing' : problems.first.message}.',
          );
          return;
        }
        final version = a.detectVersion(read.manifest);
        final labels = await _labels(
          shown.feed,
          shown.checks,
          partialSupport: version.support == a.Support.partial,
        );
        if (request != _request) return;
        state = AddPreview(
          FeedPreview(
            url: url,
            version: version,
            read11: read,
            feed: shown.feed,
            checks: shown.checks,
            labels: labels,
            keptFeedId: match?.id,
          ),
        );
      case LoadNotModified():
        // Never sent: there are no validators before a feed is followed.
        state = const AddProblem('The server sent nothing to read.');
      case Loaded(:final fetch, :final checked):
        final stored = fetch.permanentUrl ?? url;
        final match = await store.findByUrl({url, stored, fetch.finalUrl});
        if (request != _request) return;
        if (match != null && match.followed) {
          state = AddAlreadyFollowing(match);
          return;
        }
        state = switch (checked.result) {
          a.FeedUnreadable() && final r => AddProblem(unreadableMessage(r)),
          a.FeedIsList() => const AddProblem(
            "This is a feed list, but FTL couldn't read it.",
          ),
          a.FeedIsRoot11() => const AddProblem(
            "This is an Ansybl 1.1 manifest, but FTL couldn't read the feed "
            'root it belongs to.',
          ),
          a.FeedNotSupported(:final version) => AddPreview(
            FeedPreview(
              url: stored,
              version: version,
              fetch: fetch,
              keptFeedId: match?.id,
            ),
          ),
          a.FeedRead(:final version, :final feed) => AddPreview(
            FeedPreview(
              url: stored,
              version: version,
              fetch: fetch,
              feed: feed,
              checks: checked.checks,
              labels: await _labels(
                feed,
                checked.checks,
                partialSupport: version.support == a.Support.partial,
              ),
              keptFeedId: match?.id,
            ),
          ),
        };
    }
  }

  Future<Map<ItemLabel, int>> _labels(
    a.Feed feed,
    List<a.ItemCheck> checks, {
    required bool partialSupport,
  }) async {
    final trusted = await ref
        .read(feedStoreProvider)
        .trustedKeysOfFollowedFeeds();
    final own = feed.author.publicKey?.encoded;
    if (own != null) trusted.add(own);
    final counts = <ItemLabel, int>{};
    for (final check in checks) {
      final label = labelFor(
        status: check.status,
        signedBy: check.key?.encoded,
        trustedKeys: trusted,
        partialSupport: partialSupport,
      );
      counts[label] = (counts[label] ?? 0) + 1;
    }
    return counts;
  }

  /// Follows the previewed feed: the first and only time it's stored.
  Future<void> follow() async {
    final current = state;
    if (current is! AddPreview) return;
    final p = current.preview;
    state = AddFollowing(p);
    final writer = ref.read(feedWriterProvider);
    try {
      final id = switch (p.feed) {
        _ when p.read11 != null => await writer.saveRead11(
          feedId: p.keptFeedId,
          read: p.read11!,
        ),
        final feed? => await writer.saveRead(
          feedId: p.keptFeedId,
          url: p.url,
          feed: feed,
          version: p.version,
          checks: p.checks,
          etag: p.fetch?.etag,
          lastModified: p.fetch?.lastModified,
        ),
        null => await writer.followNotSupported(
          feedId: p.keptFeedId,
          url: p.url,
          version: p.version,
          appVersion: await ref.read(appVersionProvider.future),
        ),
      };
      if (p.read11 case final read? when read.movedTo != null) {
        final refresher = await ref.read(refresherProvider.future);
        await refresher.moveAfterFollow(id, read);
      }
      if (!ref.mounted) return;
      state = AddFollowed(feedId: id, title: p.title);
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = AddProblem("Couldn't save the feed: $e");
    }
  }

  /// Subscribes to the previewed list (D42): every source is followed and
  /// kept in step with the list.
  Future<void> subscribe() async {
    final current = state;
    if (current is! AddListPreview || current.busy) return;
    state = current.copyWith(busy: true);
    try {
      await ref.read(listFollowerProvider).subscribe(current.read);
      if (!ref.mounted) return;
      final title = current.read.check.title ?? 'the list';
      state = AddFollowed(feedId: -1, title: title);
    } on Object catch (e) {
      if (!ref.mounted) return;
      state = AddProblem("Couldn't subscribe: $e");
    }
  }

  /// Follows source [index] of the previewed list on its own (D42).
  Future<void> followSource(int index) async {
    final current = state;
    if (current is! AddListPreview) return;
    if (current.sources.containsKey(index)) return;
    state = current.copyWith(sources: {...current.sources, index: null});
    SourceResult result;
    try {
      result = await ref
          .read(listFollowerProvider)
          .followSource(current.read.check.sources[index]);
    } on Object {
      result = SourceResult.unreadable;
    }
    if (!ref.mounted) return;
    final now = state;
    if (now is AddListPreview && identical(now.read, current.read)) {
      state = now.copyWith(sources: {...now.sources, index: result});
    }
  }

  /// Back to an empty form, e.g. when the address is edited.
  void clear() {
    _request++;
    state = const AddIdle();
  }
}
