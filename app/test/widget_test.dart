import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:ansybl/ansybl.dart' show SignatureStatus, supportedVersions;
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ftl/data/database.dart';
import 'package:ftl/data/item_store.dart';
import 'package:ftl/features/common/item_list.dart';
import 'package:ftl/features/common/refresh_message.dart';
import 'package:material_ui/material_ui.dart';

import 'support/feed_host11.dart';
import 'support/harness.dart';

void main() {
  testWidgets('the app starts on an empty feed list that says how to add one', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.pump();

    expect(find.widgetWithText(AppBar, 'FTL'), findsOneWidget);
    expect(find.text('No feeds yet'), findsOneWidget);
    expect(find.textContaining('share a link to FTL'), findsOneWidget);
    await h.finish();
  });

  testWidgets('About shows the version, licence and source, and goes back', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.pump();

    await tester.tap(find.byTooltip('About'));
    await h.settle();

    expect(find.widgetWithText(AppBar, 'About'), findsOneWidget);
    expect(find.text('0.0.1'), findsOneWidget);
    expect(find.text(supportedVersions.join(', ')), findsOneWidget);
    expect(find.textContaining('MIT'), findsOneWidget);
    expect(find.text('github.com/Nixon-Joseph/ftl'), findsOneWidget);

    await tester.pageBack();
    await h.settle();
    expect(find.text('No feeds yet'), findsOneWidget);
    await h.finish();
  });

  testWidgets("the app follows the phone's light or dark setting (F13)", (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final h = Harness(tester);
    await h.pump();

    final context = tester.element(find.text('No feeds yet'));
    expect(Theme.of(context).brightness, Brightness.dark);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await h.settle();
    expect(Theme.of(context).brightness, Brightness.light);
    await h.finish();
  });

  group('Add feed (F1)', () {
    testWidgets('preview, then Follow: stored only on Follow, then listed', (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();

      await h.addViaScreen('fixtures.example/feed.ansybl');
      expect(find.text('FTL test feed'), findsOneWidget);
      expect(find.text('by Ada Test'), findsOneWidget);
      expect(find.textContaining('Ansybl 1.0 · 3 items'), findsOneWidget);
      expect(find.textContaining('Newest: Third'), findsOneWidget);
      expect(find.text('3 items are signed by this feed'), findsOneWidget);
      expect(await h.db.select(h.db.feeds).get(), isEmpty);

      await tester.tap(find.text('Follow'));
      await h.settle();

      expect(find.widgetWithText(AppBar, 'FTL'), findsOneWidget);
      expect(find.text('Following FTL test feed'), findsOneWidget);
      expect(find.text('FTL test feed'), findsOneWidget);
      expect(find.text('3'), findsOneWidget, reason: 'unread count');
      final feed = (await h.db.select(h.db.feeds).get()).single;
      expect(feed.url, feedUrl);
      expect(await h.db.select(h.db.items).get(), hasLength(3));
      await h.finish();
    });

    testWidgets('an http:// address is refused with the reason (D15)', (
      tester,
    ) async {
      final h = Harness(tester);
      await h.pump();
      await h.addViaScreen('http://fixtures.example/feed.ansybl');
      expect(
        find.textContaining('FTL only follows https:// feeds'),
        findsOneWidget,
      );
      expect(h.web.requested, isEmpty);
      await h.finish();
    });

    testWidgets('a web page, a 404 and a non-feed get their messages', (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages['https://fixtures.example/page'] = fixture('web-page.txt');
      h.web.pages['https://fixtures.example/json'] = '{"hello": 1}';
      await h.pump();

      await h.addViaScreen('https://fixtures.example/page');
      expect(
        find.text(
          'This is a web page, not an Ansybl feed. Finding feeds from web '
          'pages comes in a later version.',
        ),
        findsOneWidget,
      );

      await tester.enterText(
        find.byType(TextField),
        'https://fixtures.example/gone',
      );
      await tester.tap(find.text('Preview'));
      await h.settle();
      expect(
        find.text('There is no feed at this address (HTTP 404).'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byType(TextField),
        'https://fixtures.example/json',
      );
      await tester.tap(find.text('Preview'));
      await h.settle();
      expect(
        find.text("This address doesn't serve an Ansybl feed."),
        findsOneWidget,
      );
      await h.finish();
    });

    testWidgets('a newer major version can be followed, to read later (F6)', (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('version-2.0.ansybl');
      await h.pump();

      await h.addViaScreen(feedUrl);
      const message =
          "This feed uses Ansybl 2.0, which FTL can't read yet. It will be "
          'tried again after FTL updates.';
      expect(find.text('$message You can follow it now.'), findsOneWidget);
      await tester.tap(find.text('Follow'));
      await h.settle();
      expect(
        find.text("Uses Ansybl 2.0, which FTL can't read yet"),
        findsOneWidget,
      );
      await tester.tap(find.byTooltip('Warnings'));
      await h.settle();
      expect(find.text(message), findsOneWidget);
      await h.finish();
    });

    testWidgets('a newer 1.x is read, with a banner (F6, D9)', (tester) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('version-1.2.ansybl');
      await h.pump();

      const banner =
          'This feed uses Ansybl 1.2, which this version of FTL '
          "doesn't fully support. Some content may be missing.";
      await h.addViaScreen(feedUrl);
      expect(find.text(banner), findsOneWidget);
      await tester.tap(find.text('Follow'));
      await h.settle();
      expect(find.byTooltip('Warnings'), findsNothing);

      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      expect(find.text(banner), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(2), reason: 'its items');
      await h.finish();
    });

    testWidgets('a feed already followed is recognised, not added twice', (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();
      await h.addViaScreen(feedUrl);
      await tester.tap(find.text('Follow'));
      await h.settle();

      await h.addViaScreen(feedUrl);
      expect(find.text('You already follow FTL test feed.'), findsOneWidget);
      expect(find.text('Follow'), findsNothing);
      expect(await h.db.select(h.db.feeds).get(), hasLength(1));
      await h.finish();
    });

    testWidgets('a shared link opens Add feed with a preview', (tester) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();

      h.shares.add('Look at this feed: $feedUrl.');
      await h.settle();
      expect(find.widgetWithText(AppBar, 'Add feed'), findsOneWidget);
      expect(find.text(feedUrl), findsOneWidget);
      expect(find.text('FTL test feed'), findsOneWidget);
      expect(find.text('Follow'), findsOneWidget);
      await h.finish();
    });
  });

  group('the feed list (F2)', () {
    testWidgets('Unfollow asks first, then removes the feed', (tester) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();
      await h.addViaScreen(feedUrl);
      await tester.tap(find.text('Follow'));
      await h.settle();

      await tester.longPress(find.text('FTL test feed'));
      await h.settle();
      await tester.tap(find.text('Unfollow'));
      await h.settle();
      expect(find.text('Unfollow FTL test feed?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Unfollow'));
      await h.settle();

      expect(find.text('No feeds yet'), findsOneWidget);
      expect(await h.db.select(h.db.feeds).get(), isEmpty);
      await h.finish();
    });

    testWidgets('a feed with failed checks shows a warning mark', (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('changed-body.ansybl');
      await h.pump();
      await h.addViaScreen(feedUrl);
      expect(find.textContaining("match its signature"), findsOneWidget);
      await tester.tap(find.text('Follow'));
      await h.settle();

      await tester.tap(find.byTooltip('Warnings'));
      await h.settle();
      expect(
        find.textContaining("doesn't pass the signature check"),
        findsOneWidget,
      );
      await h.finish();
    });

    testWidgets('sorting by title is remembered', (tester) async {
      final h = Harness(tester);
      final now = DateTime.now();
      for (final (title, changed) in [
        ('Beta', now.subtract(const Duration(days: 3))),
        ('alpha', now.subtract(const Duration(days: 9))),
        ('Gamma', now.subtract(const Duration(hours: 1))),
      ]) {
        await h.db
            .into(h.db.feeds)
            .insert(
              FeedsCompanion.insert(
                url: 'https://fixtures.example/$title',
                addedAt: now,
                title: Value(title),
                lastChangeAt: Value(changed),
                lastFetchAt: Value(now),
              ),
            );
      }
      await h.pump();

      List<String> order() => [
        for (final t in tester.widgetList<ListTile>(find.byType(ListTile)))
          ((t.title! as Text).data!),
      ];
      expect(order(), ['Gamma', 'Beta', 'alpha']);

      await tester.tap(find.byTooltip('Sort'));
      await h.settle();
      await tester.tap(find.text('By title'));
      await h.settle();
      expect(order(), ['alpha', 'Beta', 'Gamma']);
      expect((await h.db.select(h.db.settings).getSingle()).value, 'title');
      await h.finish();
    });
  });

  group('reading (F8)', () {
    /// The item lists' titles, top to bottom.
    List<String> titles(WidgetTester tester) => [
      for (final t in tester.widgetList<ListTile>(find.byType(ListTile)))
        ((t.title! as Text).data!),
    ];

    Future<int> addFeed(
      AppDatabase db,
      String title,
      List<(String, DateTime?, bool)> items, {
      bool followed = true,
    }) async {
      final now = DateTime.now();
      final feedId = await db
          .into(db.feeds)
          .insert(
            FeedsCompanion.insert(
              url: 'https://fixtures.example/$title',
              addedAt: now,
              title: Value(title),
              followed: Value(followed),
              lastFetchAt: Value(now),
            ),
          );
      for (final (text, published, read) in items) {
        await db
            .into(db.items)
            .insert(
              ItemsCompanion.insert(
                feedId: feedId,
                itemId: 'https://fixtures.example/$title/$text',
                title: Value(text),
                published: Value(published),
                raw: '{}',
                signatureStatus: SignatureStatus.valid,
                read: Value(read),
                firstSeenAt: now.subtract(const Duration(days: 30)),
                updatedAt: now,
              ),
            );
      }
      return feedId;
    }

    testWidgets("a feed's screen lists its items newest first", (tester) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();
      await h.addViaScreen(feedUrl);
      await tester.tap(find.text('Follow'));
      await h.settle();

      await tester.tap(find.text('FTL test feed'));
      await h.settle();

      expect(find.widgetWithText(AppBar, 'FTL test feed'), findsOneWidget);
      // A title, else the start of the HTML or the text, as plain text.
      expect(titles(tester), [
        'Third: Markdown with an image',
        'Second, in HTML.',
        'Item 1',
      ]);
      expect(find.bySemanticsLabel(RegExp(r'\bUnread\b')), findsNWidgets(3));

      await tester.pageBack();
      await h.settle();
      expect(find.text('FTL test feed'), findsOneWidget);
      await h.finish();
    });

    testWidgets('All mixes every followed feed newest first', (tester) async {
      final h = Harness(tester);
      final now = DateTime.now();
      DateTime ago(int hours) => now.subtract(Duration(hours: hours));
      await addFeed(h.db, 'Alpha', [
        ('A old', ago(50), false),
        ('A new', ago(1), false),
      ]);
      await addFeed(h.db, 'Beta', [
        ('B mid', ago(5), true),
        ('B undated', null, false),
      ]);
      await addFeed(h.db, 'Gone', [
        ('Starred leftover', ago(2), false),
      ], followed: false);
      await h.pump();

      await tester.tap(tab('All'));
      await h.settle();

      expect(find.widgetWithText(AppBar, 'All'), findsOneWidget);
      // Undated items sort by when FTL first saw them (30 days ago here);
      // unfollowed feeds' items aren't in All (D14).
      expect(titles(tester), ['A new', 'B mid', 'A old', 'B undated']);
      expect(find.text('Alpha · 1 h ago'), findsOneWidget);
      expect(find.text('Beta · 5 h ago'), findsOneWidget);
      await h.finish();
    });

    testWidgets('Unread only applies to All and every feed, and is kept', (
      tester,
    ) async {
      final h = Harness(tester);
      final now = DateTime.now();
      final alpha = await addFeed(h.db, 'Alpha', [
        ('A read', now, true),
        ('A unread', now.subtract(const Duration(hours: 1)), false),
      ]);
      await h.pump();

      await tester.tap(tab('All'));
      await h.settle();
      expect(titles(tester), ['A read', 'A unread']);

      await tester.tap(find.byTooltip('Show unread only'));
      await h.settle();
      expect(titles(tester), ['A unread']);
      expect(await h.db.select(h.db.settings).get(), [
        isA<Setting>().having((s) => s.value, 'value', 'true'),
      ]);

      await tester.tap(tab('Feeds'));
      await h.settle();
      await tester.tap(find.text('Alpha'));
      await h.settle();
      expect(titles(tester), ['A unread']);

      await (h.db.update(h.db.items)..where((i) => i.feedId.equals(alpha)))
          .write(const ItemsCompanion(read: Value(true)));
      await h.settle();
      expect(find.text('No unread items'), findsOneWidget);

      await tester.tap(find.byTooltip('Show all items'));
      await h.settle();
      expect(titles(tester), ['A read', 'A unread']);
      await h.finish();
    });
  });

  group('an Ansybl 1.1 feed (F5)', () {
    testWidgets('previewed from its feed root, followed, and read', (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.root11 = 'spec/feeds/$exampleHex';
      await h.pump();

      await h.addViaScreen('$exampleRoot');
      expect(find.text('Field Notes'), findsOneWidget);
      expect(find.textContaining('Ansybl 1.1 · 4 items'), findsOneWidget);
      expect(find.text('4 items are signed by this feed'), findsOneWidget);
      expect(find.textContaining("doesn't check out"), findsNothing);
      expect(await h.db.select(h.db.feeds).get(), isEmpty);

      await tester.tap(find.text('Follow'));
      await h.settle();
      expect(find.text('Following Field Notes'), findsOneWidget);
      expect(find.text('4'), findsOneWidget, reason: 'unread count');

      // Every field of a 1.1 item is signed (D41): none is marked.
      await tester.tap(find.text('Field Notes'));
      await h.settle();
      await tester.tap(find.text('Hello'));
      await h.settle();
      await tester.scrollUntilVisible(find.text('#meta'), 100);
      expect(find.text('#ansybl'), findsOneWidget);
      expect(find.textContaining('Not covered by the signature'), findsNothing);
      expect(find.textContaining('not covered by the signature'), findsNothing);
      await h.finish();
    });

    testWidgets('Load older at the end of the feed (F5)', (tester) async {
      final h = Harness(tester)..history11 = 1;
      h.web.root11 = 'spec/feeds/$exampleHex';
      await h.pump();
      await h.addViaScreen('$exampleRoot');
      await tester.tap(find.text('Follow'));
      await h.settle();
      await tester.tap(find.text('Field Notes'));
      await h.settle();
      expect(find.text('Hello'), findsNothing);

      await tester.tap(find.text('Load older'));
      await h.settle();
      expect(find.text('3 older items'), findsOneWidget);
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Load older'), findsNothing, reason: 'none older');
      await h.finish();
    });

    testWidgets("feed details lists a 1.1 feed's checks (F11)", (tester) async {
      final h = Harness(tester);
      h.web.root11 = 'changed-entry/$exampleHex';
      await h.pump();
      await h.addViaScreen('$exampleRoot');
      await tester.tap(find.text('Follow'));
      await h.settle();
      await tester.tap(find.text('Field Notes'));
      await h.settle();
      await tester.tap(find.byTooltip('Feed details'));
      await h.settle();

      await tester.scrollUntilVisible(
        find.text('Chunk 1 open, 6 entries in all'),
        100,
        // The list, not a key's selectable text.
        scrollable: find.byType(Scrollable).first,
      );
      await tester.scrollUntilVisible(
        find.text('Chain'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      for (final what in ['Key bundle', 'Manifest', 'Head', 'Index']) {
        expect(find.text(what), findsOneWidget, reason: what);
      }
      // The reply was changed: its chunk and the chain say so; the rest
      // checks out.
      expect(find.text('Chunk 0'), findsOneWidget);
      expect(find.text('Chunk 1 (open)'), findsOneWidget);
      expect(find.text('Checks out'), findsNWidgets(5));
      expect(
        find.textContaining("doesn't match (posts/chunk/000001.ansybl:"),
        findsOneWidget,
      );
      expect(find.text('Feed details are not signed'), findsNothing);
      await h.finish();
    });

    testWidgets('a feed list: one by one, or subscribe (D42)', (tester) async {
      const listUrl = 'https://example.com/l/3f9c2a.ansybl';
      final h = Harness(tester);
      h.web.root11 = 'spec/feeds/$exampleHex';
      h.web.pages[listUrl] = File('$fixtures11/spec/unlisted-list.ansybl')
          .readAsStringSync();
      await h.pump();
      await h.addViaScreen(listUrl);

      expect(find.text('Timeline for one reader'), findsOneWidget);
      expect(
        find.text('Feed list · 3 feeds · unlisted: shared by link'),
        findsOneWidget,
      );
      expect(find.textContaining('private'), findsNothing);
      expect(find.text('Follow'), findsNWidgets(3));

      // The example feed, on its own.
      await tester.tap(find.text('Follow').last);
      await h.settle();
      expect(find.text('Following'), findsOneWidget);
      expect(find.text('Follow'), findsNWidgets(2));

      await tester.ensureVisible(find.text('Subscribe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Subscribe'));
      await h.settle();
      expect(
        find.text('Subscribed to Timeline for one reader'),
        findsOneWidget,
      );
      final feed = (await h.db.select(h.db.feeds).get()).single;
      expect(feed.listId, isNull, reason: 'followed by the person first');
      expect(await h.db.select(h.db.feedLists).get(), hasLength(1));
      await h.finish();
    });

    testWidgets('a subscribed list reads as one feed (D43)', (tester) async {
      final h = Harness(tester);
      await h.pump();
      await h.addViaScreen(demoAddress('list'));
      await tester.ensureVisible(find.text('Subscribe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Subscribe'));
      await h.settle();
      await tester.pump(const Duration(seconds: 5));
      await h.settle();

      // Home: one row for the list, none for its feeds.
      expect(await h.db.select(h.db.feeds).get(), hasLength(4));
      expect(find.byType(ListTile), findsOneWidget);
      expect(find.text('Every FTL demo feed'), findsOneWidget);
      expect(find.textContaining('4 feeds · changed'), findsOneWidget);

      // Opened: every feed's items, mixed by date, each with its feed.
      await tester.tap(find.text('Every FTL demo feed'));
      await h.settle();
      List<ItemEntry> shown() => [
        for (final t in tester.widgetList<ItemTile>(find.byType(ItemTile)))
          t.entry,
      ];
      final newest = shown();
      expect(newest.map((e) => e.feedTitle).toSet(), hasLength(greaterThan(2)));
      for (var i = 1; i < newest.length; i++) {
        expect(newest[i].date.isAfter(newest[i - 1].date), isFalse);
      }

      // The person's own order, kept.
      await tester.tap(find.byTooltip('More'));
      await h.settle();
      await tester.tap(find.text('Oldest first'));
      await h.settle();
      final oldest = shown();
      expect(oldest.first.date.isBefore(newest.last.date), isTrue);
      for (var i = 1; i < oldest.length; i++) {
        expect(oldest[i].date.isBefore(oldest[i - 1].date), isFalse);
      }
      // Older items load at the old end: here, the top.
      final before = (await h.db.select(h.db.items).get()).length;
      await tester.tap(find.text('Load older'));
      await h.settle();
      final after = (await h.db.select(h.db.items).get()).length;
      expect(after, greaterThan(before));

      // Mark all as read covers every feed on it.
      await tester.tap(find.byTooltip('Mark all as read'));
      await h.settle();
      expect(
        (await h.db.select(h.db.items).get()).where(
          (i) => !i.read && !i.removedByPublisher,
        ),
        isEmpty,
      );

      // Its details name the feeds, and unsubscribe.
      await tester.tap(find.byTooltip('More'));
      await h.settle();
      await tester.tap(find.text('List details'));
      await h.settle();
      expect(find.text('FTL demo: moved'), findsOneWidget);
      expect(find.textContaining(demoAddress('list')), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Unsubscribe'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Unsubscribe'));
      await h.settle();
      await tester.tap(find.widgetWithText(FilledButton, 'Unsubscribe'));
      await h.settle();
      expect(find.text('No feeds yet'), findsOneWidget);
      expect(await h.db.select(h.db.feeds).get(), isEmpty);
      await h.finish();
    });

    testWidgets('a feed followed on its own keeps its row beside the list', (
      tester,
    ) async {
      final h = Harness(tester);
      await h.pump();
      await h.addViaScreen(demoAddress('stranger'));
      await tester.ensureVisible(find.text('Follow'));
      await tester.tap(find.text('Follow'));
      await h.settle();
      await h.addViaScreen(demoAddress('list'));
      await tester.ensureVisible(find.text('Subscribe'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Subscribe'));
      await h.settle();

      expect(find.text('FTL demo: says it moved'), findsOneWidget);
      expect(find.textContaining('4 feeds'), findsOneWidget);
      expect(find.byType(ListTile), findsNWidgets(2));
      await h.finish();
    });

    testWidgets('a broken history shows on the preview (D10)', (tester) async {
      final h = Harness(tester);
      h.web.root11 = 'broken-chain/$exampleHex';
      await h.pump();
      await h.addViaScreen('$exampleRoot/feed.ansybl');
      expect(
        find.textContaining("This feed's history doesn't check out"),
        findsOneWidget,
      );
      await h.finish();
    });
  });

  testWidgets('the tab bar leaves no room for the status bar', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 38, bottom: 24);
    tester.view.viewPadding = const FakeViewPadding(top: 38, bottom: 24);
    addTearDown(tester.view.reset);
    final h = Harness(tester);
    await h.pump();
    // Its own 56, and the gesture area under it.
    expect(tester.getSize(find.byType(NavigationBar)).height, 56 + 24);
    await h.finish();
  });

  testWidgets('a feed of 500 items is followed and listed lazily (F7)', (
    tester,
  ) async {
    final h = Harness(tester);
    h.web.pages[feedUrl] = jsonEncode({
      'version': 'https://ansybl.org/version/1.0',
      'title': 'Five hundred',
      // Unsigned items: this is about listing, not checking.
      'author': {
        'name': 'Perf',
        'public_key': 'ed25519:${base64.encode(List.filled(32, 1))}',
      },
      'items': [
        for (var i = 0; i < 500; i++)
          {
            'id': 'https://fixtures.example/p/$i',
            'title': 'Item $i',
            'content_text': 'Body $i',
            'date_published': DateTime.utc(
              2026,
              1,
              1,
            ).add(Duration(hours: i)).toIso8601String(),
          },
      ],
    });
    await h.pump();
    await h.addViaScreen(feedUrl);
    await tester.tap(find.text('Follow'));
    await h.settle();
    expect(await h.db.select(h.db.items).get(), hasLength(500));

    await tester.tap(find.text('Five hundred'));
    await h.settle();
    // Only what's on screen is built.
    expect(find.byType(ItemTile).evaluate().length, lessThan(30));
    await tester.scrollUntilVisible(
      find.text('Item 0'),
      2000,
      maxScrolls: 100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Item 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await h.finish();
  });

  group('the item screen (F8)', () {
    Future<Harness> openThird(WidgetTester tester) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();
      await h.addViaScreen(feedUrl);
      await tester.tap(find.text('Follow'));
      await h.settle();
      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      await tester.tap(find.text('Third: Markdown with an image'));
      await h.settle();
      return h;
    }

    testWidgets('shows every field, marking the unsigned ones', (tester) async {
      final h = await openThird(tester);

      expect(find.text('Third: Markdown with an image'), findsOneWidget);
      expect(find.text('by Ada Test'), findsOneWidget);
      // Markdown wins over the summary, rendered.
      expect(
        find.textContaining('Hello world.', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('two', findRichText: true), findsOneWidget);
      expect(
        find.textContaining('· not covered by the signature'),
        findsOneWidget,
        reason: 'the edit date',
      );
      // The image attachment shows inline, described by its alt text.
      expect(
        find.bySemanticsLabel(RegExp('A screenshot of the game')),
        findsOneWidget,
      );
      expect(
        h.web.requested,
        contains(Uri.parse('https://fixtures.example/img/3.png')),
      );
      await tester.scrollUntilVisible(
        find.text('Not covered by the signature: tags'),
        100,
      );
      expect(find.text('#gamedev'), findsOneWidget);
      expect(find.text('#flutter'), findsOneWidget);
      expect(find.text('Not covered by the signature: tags'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Not covered by the signature: counts'),
        100,
      );
      expect(find.text('7 likes'), findsOneWidget);
      expect(find.text('2 replies'), findsOneWidget);
      expect(find.text('1 share'), findsOneWidget);
      expect(find.text('Not covered by the signature: counts'), findsOneWidget);
      await h.finish();
    });

    testWidgets('a link shows its address and opens only when confirmed', (
      tester,
    ) async {
      final h = await openThird(tester);

      await tester.tap(find.byTooltip('Open in browser'));
      await h.settle();
      expect(find.text('Open in your browser?'), findsOneWidget);
      expect(find.text('https://fixtures.example/p/3'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await h.settle();
      expect(h.opened, isEmpty);

      await tester.scrollUntilVisible(find.text('2 replies'), 100);
      await tester.tap(find.text('2 replies'));
      await h.settle();
      expect(find.text('https://fixtures.example/p/3/replies'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await h.settle();
      expect(h.opened, [Uri.parse('https://fixtures.example/p/3/replies')]);

      await tester.pageBack();
      await h.settle();
      expect(find.widgetWithText(AppBar, 'FTL test feed'), findsOneWidget);
      await h.finish();
    });
  });

  group('item bodies (F8)', () {
    Future<Harness> openItem(
      WidgetTester tester, {
      String? markdown,
      String? html,
      Map<String, Uint8List> images = const {},
      String? loadImages,
    }) async {
      final h = Harness(tester);
      h.web.images.addAll(images);
      if (loadImages != null) {
        await h.db
            .into(h.db.settings)
            .insert(
              SettingsCompanion.insert(key: 'images.load', value: loadImages),
            );
      }
      final now = DateTime.now();
      final feedId = await h.db
          .into(h.db.feeds)
          .insert(
            FeedsCompanion.insert(
              url: feedUrl,
              addedAt: now,
              title: const Value('Bodies'),
              lastFetchAt: Value(now),
            ),
          );
      await h.db
          .into(h.db.items)
          .insert(
            ItemsCompanion.insert(
              feedId: feedId,
              itemId: 'https://fixtures.example/p/9',
              url: const Value('https://fixtures.example/p/9'),
              title: const Value('Body test'),
              contentMarkdown: Value(markdown),
              contentHtml: Value(html),
              published: Value(now),
              raw: '{}',
              signatureStatus: SignatureStatus.valid,
              firstSeenAt: now,
              updatedAt: now,
            ),
          );
      await h.pump();
      await tester.tap(find.text('Bodies'));
      await h.settle();
      await tester.tap(find.text('Body test'));
      await h.settle();
      return h;
    }

    testWidgets('a link in a post shows its address before opening', (
      tester,
    ) async {
      final h = await openItem(
        tester,
        markdown: 'See [the post](/p/8) and [this](javascript:alert(1)).',
      );

      await tester.tapOnText(find.textRange.ofSubstring('the post'));
      await h.settle();
      expect(find.text('Open in your browser?'), findsOneWidget);
      expect(find.text('https://fixtures.example/p/8'), findsOneWidget);
      await tester.tap(find.text('Open'));
      await h.settle();
      expect(h.opened, [Uri.parse('https://fixtures.example/p/8')]);

      // A javascript: link is plain text: nothing to tap.
      await tester.tapOnText(find.textRange.ofSubstring('this'));
      await h.settle();
      expect(find.text('Open in your browser?'), findsNothing);
      expect(h.opened, hasLength(1));
    });

    testWidgets('HTML is rendered without scripts; images load by default', (
      tester,
    ) async {
      const cat = 'https://images.example/cat.png';
      final h = await openItem(
        tester,
        html:
            '<p>Before<script>document.title="x"</script> after</p>'
            '<img src="$cat" alt="A cat" width="40" height="20">',
        images: {cat: png},
      );

      expect(
        find.textContaining('Before after', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('document', findRichText: true), findsNothing);
      expect(h.web.requested, contains(Uri.parse(cat)));
      expect(find.bySemanticsLabel(RegExp('A cat')), findsOneWidget);
      expect(find.textContaining('tap to load'), findsNothing);
    });

    testWidgets('Only when tapped: a placeholder with the host first', (
      tester,
    ) async {
      const cat = 'https://images.example/cat.png';
      final h = await openItem(
        tester,
        html: '<p>Text</p><img src="$cat" alt="A cat">',
        images: {cat: png},
        loadImages: 'whenTapped',
      );

      expect(find.text('A cat'), findsOneWidget);
      expect(find.text('images.example · tap to load'), findsOneWidget);
      expect(h.web.requested, isNot(contains(Uri.parse(cat))));

      await tester.tap(find.text('images.example · tap to load'));
      await h.settle();
      expect(h.web.requested, contains(Uri.parse(cat)));
      expect(find.textContaining('tap to load'), findsNothing);
    });
  });

  group('on-phone actions (F9)', () {
    Future<Harness> follow(WidgetTester tester) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();
      await h.addViaScreen(feedUrl);
      await tester.tap(find.text('Follow'));
      await h.settle();
      return h;
    }

    Future<Item> itemTitled(Harness h, String title) async =>
        (await (h.db.select(
          h.db.items,
        )..where((i) => i.title.equals(title))).get()).single;

    testWidgets('opening an item marks it read; it can be unread again', (
      tester,
    ) async {
      final h = await follow(tester);
      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      await tester.tap(find.text('Third: Markdown with an image'));
      await h.settle();
      expect(
        (await itemTitled(h, 'Third: Markdown with an image')).read,
        isTrue,
      );

      await tester.tap(find.byTooltip('More'));
      await h.settle();
      await tester.tap(find.text('Mark as unread'));
      await h.settle();
      expect(
        (await itemTitled(h, 'Third: Markdown with an image')).read,
        isFalse,
      );

      await tester.pageBack();
      await h.settle();
      expect(find.bySemanticsLabel(RegExp(r'\bUnread\b')), findsNWidgets(3));
      await h.finish();
    });

    testWidgets('Mark all as read, and Undo', (tester) async {
      final h = await follow(tester);
      await tester.tap(find.text('FTL test feed'));
      await h.settle();

      await tester.tap(find.byTooltip('Mark all as read'));
      await h.settle();
      expect(find.text('3 items marked as read'), findsOneWidget);
      expect(
        (await h.db.select(h.db.items).get()).where((i) => !i.read),
        isEmpty,
      );

      await tester.tap(find.text('Undo'));
      await h.settle();
      expect(
        (await h.db.select(h.db.items).get()).where((i) => !i.read),
        hasLength(3),
      );
      await h.finish();
    });

    testWidgets('a star survives unfollowing; unstarring then removes it', (
      tester,
    ) async {
      final h = await follow(tester);
      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      await tester.tap(find.text('Second, in HTML.'));
      await h.settle();
      await tester.tap(find.byTooltip('Star'));
      await h.settle();
      expect(find.byTooltip('Unstar'), findsOneWidget);
      await tester.pageBack();
      await h.settle();
      await tester.pageBack();
      await h.settle();

      // Unfollow (D14): the starred item stays, in Starred.
      await tester.longPress(find.text('FTL test feed'));
      await h.settle();
      await tester.tap(find.text('Unfollow'));
      await h.settle();
      await tester.tap(find.widgetWithText(FilledButton, 'Unfollow'));
      await h.settle();
      expect(find.text('No feeds yet'), findsOneWidget);

      await tester.tap(tab('Starred'));
      await h.settle();
      expect(find.text('Second, in HTML.'), findsOneWidget);
      expect(find.textContaining('FTL test feed ·'), findsOneWidget);

      await tester.tap(find.text('Second, in HTML.'));
      await h.settle();
      await tester.tap(find.byTooltip('Unstar'));
      await h.settle();
      expect(find.text('Unstar and remove?'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await h.settle();

      expect(find.widgetWithText(AppBar, 'Starred'), findsOneWidget);
      expect(find.text('Second, in HTML.'), findsNothing);
      expect(await h.db.select(h.db.items).get(), isEmpty);
      expect(await h.db.select(h.db.feeds).get(), isEmpty);
      await h.finish();
    });

    testWidgets('Share sends the title and address', (tester) async {
      final h = await follow(tester);
      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      await tester.tap(find.text('Third: Markdown with an image'));
      await h.settle();
      await tester.tap(find.byTooltip('Share'));
      await h.settle();
      expect(h.sharedOut, [
        (
          'Third: Markdown with an image\nhttps://fixtures.example/p/3',
          'Third: Markdown with an image',
        ),
      ]);
      await h.finish();
    });
  });

  group('labels (F7, D12)', () {
    const personal = 'https://develgame.example/personal.ansybl';
    const project = 'https://develgame.example/project.ansybl';

    String dev(String which) => File(
      '../packages/ansybl/test/fixtures/1.0/develgame-$which-2026-12-16.ansybl',
    ).readAsStringSync();

    Future<void> follow(Harness h, String url) async {
      await h.addViaScreen(url);
      await h.tester.ensureVisible(find.text('Follow'));
      await h.settle();
      await h.tester.tap(find.text('Follow'));
      await h.settle();
      await h.tester.pump(const Duration(seconds: 5));
      await h.settle();
    }

    testWidgets('following the feed that owns a key verifies its items', (
      tester,
    ) async {
      // Tall enough for both feeds' items in All, without scrolling.
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final h = Harness(tester);
      h.web.pages[personal] = dev('personal');
      h.web.pages[project] = dev('project');
      await h.pump();
      await follow(h, personal);

      await tester.tap(tab('All'));
      await h.settle();
      final welcome = find.text('Welcome everyone!');
      expect(welcome, findsOneWidget);
      expect(
        find.bySemanticsLabel(
          RegExp(
            "Welcome everyone!.*Signed by a key FTL doesn't recognise",
            dotAll: true,
          ),
        ),
        findsOneWidget,
      );

      await tester.tap(welcome);
      await h.settle();
      expect(find.text('by DevelGame (unconfirmed)'), findsOneWidget);
      expect(
        find.text("Signed by a key FTL doesn't recognise"),
        findsOneWidget,
      );
      await tester.pageBack();
      await h.settle();

      // Follow DevelGame's own feed: its key is now one FTL trusts.
      await tester.tap(tab('Feeds'));
      await h.settle();
      await follow(h, project);
      await tester.tap(tab('All'));
      await h.settle();
      expect(welcome, findsNWidgets(2), reason: 'once from each feed');
      expect(
        find.bySemanticsLabel(
          RegExp('Welcome everyone!.*Verified', dotAll: true),
        ),
        findsNWidgets(2),
      );

      await tester.tap(welcome.first);
      await h.settle();
      expect(find.text('by DevelGame'), findsOneWidget);
      expect(find.text('Verified'), findsOneWidget);
      await h.finish();
    });

    testWidgets('a changed feed key needs Trust the new key (D16)', (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      await h.pump();
      await follow(h, feedUrl);

      // The same address now serves a feed signed with another key.
      h.web.pages[feedUrl] = dev('project');
      await tester.fling(
        find.text('FTL test feed'),
        const Offset(0, 400),
        1000,
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 300));
        await h.settle();
      }
      expect(find.byTooltip('Warnings'), findsOneWidget);

      await tester.tap(find.text('DevelGame'));
      await h.settle();
      expect(
        find.bySemanticsLabel(
          RegExp(
            "Welcome everyone!.*Signed by a key FTL doesn't recognise",
            dotAll: true,
          ),
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Welcome everyone!'));
      await h.settle();
      expect(find.textContaining("this feed's new key"), findsOneWidget);
      await tester.pageBack();
      await h.settle();
      await tester.pageBack();
      await h.settle();

      await tester.tap(find.byTooltip('Warnings'));
      await h.settle();
      expect(
        find.textContaining("This feed's key has changed"),
        findsOneWidget,
      );
      await tester.tap(find.text('Trust the new key'));
      await h.settle();
      expect(find.text('Trust the new key for DevelGame?'), findsOneWidget);
      // Shortened in the dialog; in full behind it, in feed details.
      expect(find.text('ed25519:A6EHv/POEL4d…'), findsOneWidget);
      expect(find.text('ed25519:QpsuWQq3WwsP…'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Trust the new key'),
        ),
      );
      await h.settle();
      // Feed details now show the new key as the feed's key.
      expect(find.text('New key, not trusted yet'), findsNothing);
      expect(find.text('Earlier key'), findsOneWidget);
      await tester.pageBack();
      await h.settle();

      expect(find.byTooltip('Warnings'), findsNothing);
      await tester.tap(find.text('DevelGame'));
      await h.settle();
      expect(
        find.bySemanticsLabel(
          RegExp('Welcome everyone!.*Verified', dotAll: true),
        ),
        findsOneWidget,
      );
      await h.finish();
    });

    testWidgets("a data_uri is never shown; only the signed url loads", (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('data-uri.ansybl');
      h.web.images['https://fixtures.example/img/2.png'] = png;
      await h.pump();
      await follow(h, feedUrl);
      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      await tester.tap(find.byType(ListTile).first);
      await h.settle();

      expect(
        h.web.requested.map((u) => u.toString()),
        contains('https://fixtures.example/img/2.png'),
      );
      expect(h.web.requested.where((u) => u.scheme == 'data'), isEmpty);
      for (final image in tester.widgetList<Image>(find.byType(Image))) {
        expect(image.image, isNot(isA<MemoryImage>()));
      }
      await h.finish();
    });

    testWidgets("a changed item says its signature doesn't match", (
      tester,
    ) async {
      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('changed-body.ansybl');
      await h.pump();
      await follow(h, feedUrl);
      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      expect(
        find.bySemanticsLabel(RegExp("Signature doesn't match")),
        findsWidgets,
      );
      expect(find.bySemanticsLabel(RegExp('Verified')), findsWidgets);
      await h.finish();
    });
  });

  testWidgets('feed details (F11): address, key, checks, notes, actions', (
    tester,
  ) async {
    final h = Harness(tester);
    // The details list, not the scrollables inside selectable text.
    Future<void> scrollTo(Finder f) => tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    h.web.pages[feedUrl] = fixture('bare-version.ansybl');
    await h.pump();
    await h.addViaScreen(feedUrl);
    await tester.tap(find.text('Follow'));
    await h.settle();
    await tester.pump(const Duration(seconds: 5));
    await h.settle();

    await tester.tap(find.text('FTL test feed'));
    await h.settle();
    await tester.tap(find.byTooltip('Feed details'));
    await h.settle();

    await tester.tap(find.byTooltip('Copy address'));
    await h.settle();
    expect(find.text('Address copied'), findsOneWidget);

    await tester.tap(find.byTooltip('Refresh now'));
    await h.settle();
    expect(find.text('Refreshed'), findsOneWidget);

    expect(find.text(feedUrl), findsOneWidget);
    expect(find.text('Ansybl 1.0'), findsOneWidget);
    expect(
      find.textContaining('Fingerprint b3:'),
      findsOneWidget,
      reason: 'BLAKE3 of the key, as 1.1 names identities (D41)',
    );
    await scrollTo(find.text('Items stored'));
    expect(find.text('1'), findsOneWidget, reason: 'items stored');
    expect(find.text('1 item: Verified'), findsOneWidget);

    // A tolerated schema problem is listed for the publisher (F4).
    await scrollTo(find.text('Read around'));
    expect(find.text('version'), findsOneWidget);

    await scrollTo(find.text('Unfollow'));
    await tester.tap(find.text('Unfollow'));
    await h.settle();
    await tester.tap(find.widgetWithText(FilledButton, 'Unfollow'));
    await h.settle();
    expect(find.text('No feeds yet'), findsOneWidget);
    await h.finish();
  });

  testWidgets('offline (F10): everything opens, and a pull says offline', (
    tester,
  ) async {
    final h = Harness(tester);
    h.web.pages[feedUrl] = fixture('valid.ansybl');
    await h.pump();
    await h.addViaScreen(feedUrl);
    await tester.tap(find.text('Follow'));
    await h.settle();

    h.web.offline = true;
    Future<void> pull(Finder on) async {
      await tester.fling(on, const Offset(0, 400), 1000);
      // Until the refresh's message shows; it goes away after 4 seconds.
      for (var i = 0; i < 10; i++) {
        if (find.text(offlineMessage).evaluate().isNotEmpty) return;
        await tester.pump(const Duration(milliseconds: 100));
        await h.settle();
      }
    }

    await pull(find.text('FTL test feed'));
    expect(find.text(offlineMessage), findsOneWidget);
    final feed = (await h.db.select(h.db.feeds).get()).single;
    expect(feed.failureCount, 0, reason: 'offline is not the feed failing');
    expect(feed.lastError, isNull);
    // Let the message go, so it doesn't cover the list.
    await tester.pump(const Duration(seconds: 5));
    await h.settle();

    await tester.tap(find.text('FTL test feed'));
    await h.settle();
    await tester.tap(find.text('Second, in HTML.'));
    await h.settle();
    expect(find.byTooltip('More'), findsOneWidget, reason: 'the item opened');
    await tester.pageBack();
    await h.settle();
    await tester.pageBack();
    await h.settle();

    await tester.tap(tab('All'));
    await h.settle();
    await pull(find.text('Third: Markdown with an image'));
    expect(find.text(offlineMessage), findsOneWidget);
    await h.finish();
  });

  testWidgets('Settings: Load images is kept, and the cache can be cleared', (
    tester,
  ) async {
    final h = Harness(tester);
    await h.pump();

    await tester.tap(find.byTooltip('Settings'));
    await h.settle();
    expect(find.widgetWithText(AppBar, 'Settings'), findsOneWidget);
    expect(find.text('Saved images'), findsOneWidget);

    await tester.tap(find.text('Only when tapped'));
    await h.settle();
    final row = await (h.db.select(
      h.db.settings,
    )..where((s) => s.key.equals('images.load'))).getSingle();
    expect(row.value, 'whenTapped');
    await h.finish();
  });

  test('a new database opens at the current schema version', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final row = await db.customSelect('PRAGMA user_version').getSingle();
    expect(row.read<int>('user_version'), db.schemaVersion);
  });
}
