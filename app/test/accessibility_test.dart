import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/feed_host11.dart';
import 'support/harness.dart';

/// Every screen at the phone's font size, on a small phone, with Android's
/// accessibility guidelines (F2: text follows the font size; every screen
/// works with TalkBack).
void main() {
  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('every screen at ${(scale * 100).round()}% text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..devicePixelRatio = 3; // 360 × 780: a small phone.
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final h = Harness(tester);
      h.web.pages[feedUrl] = fixture('valid.ansybl');
      for (final image in ['ada', 'icon', 'img/3']) {
        h.web.images['https://fixtures.example/$image.png'] = png;
      }

      Future<void> check(String screen) async {
        // Overflows and other layout errors fail the test on their own.
        for (final (name, guideline) in [
          ('tap targets', androidTapTargetGuideline),
          ('labels', labeledTapTargetGuideline),
          ('contrast', textContrastGuideline),
        ]) {
          await expectLater(
            tester,
            meetsGuideline(guideline),
            reason: '$screen: $name',
          );
        }
      }

      await h.pump();
      await check('feed list, empty');

      await tester.tap(find.byTooltip('Add feed'));
      await h.settle();
      await check('Add feed');
      await tester.enterText(find.byType(TextField), feedUrl);
      await tester.tap(find.text('Preview'));
      await h.settle();
      await check('Add feed preview');
      // Large text pushes it down: it must be reachable by scrolling.
      await tester.ensureVisible(find.text('Follow'));
      await h.settle();
      await tester.tap(find.text('Follow'));
      await h.settle();
      await tester.pump(const Duration(seconds: 5));
      await h.settle();
      await check('feed list');

      await tester.tap(find.text('FTL test feed'));
      await h.settle();
      await check('feed');
      await tester.tap(find.byTooltip('Feed details'));
      await h.settle();
      await check('feed details');
      await tester.pageBack();
      await h.settle();

      await tester.tap(find.text('Third: Markdown with an image'));
      await h.settle();
      await check('item');
      await tester.tap(find.byTooltip('Star'));
      await h.settle();
      await tester.pageBack();
      await h.settle();
      await tester.pageBack();
      await h.settle();

      await tester.tap(tab('All'));
      await h.settle();
      await check('All');
      await tester.tap(tab('Starred'));
      await h.settle();
      await check('Starred');
      await tester.tap(tab('Feeds'));
      await h.settle();

      await tester.tap(find.byTooltip('Settings'));
      await h.settle();
      await check('Settings');
      await tester.pageBack();
      await h.settle();

      await tester.tap(find.byTooltip('About'));
      await h.settle();
      await check('About');
      await tester.pageBack();
      await h.settle();

      await h.addViaScreen(demoAddress('list'));
      await tester.ensureVisible(find.text('Subscribe'));
      await h.settle();
      await tester.tap(find.text('Subscribe'));
      await h.settle();
      await tester.pump(const Duration(seconds: 5));
      await h.settle();
      await check('feed list with a subscribed list');
      await tester.tap(find.text('Every FTL demo feed'));
      await h.settle();
      await check('subscribed list');
      await tester.tap(find.byTooltip('More'));
      await h.settle();
      await check('subscribed list, menu');
      await tester.tap(find.text('List details'));
      await h.settle();
      await check('list details');
      await h.finish();
      semantics.dispose();
    });
  }

  testWidgets('TalkBack reads feeds, items and images plainly', (tester) async {
    final semantics = tester.ensureSemantics();
    final h = Harness(tester);
    h.web.pages[feedUrl] = fixture('valid.ansybl');
    h.web.images['https://fixtures.example/img/3.png'] = png;
    await h.pump();
    await h.addViaScreen(feedUrl);
    await tester.tap(find.text('Follow'));
    await h.settle();

    // The feed's letter icon isn't read; the count says what it counts.
    // When it changed is relative to today, so any wording of it will do.
    expect(
      find.bySemanticsLabel(
        RegExp(r'^FTL test feed\nChanged [^\n]+\n3 unread$'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('FTL test feed'));
    await h.settle();
    await tester.tap(find.text('Third: Markdown with an image'));
    await h.settle();
    // The image says its description, once.
    expect(find.bySemanticsLabel('A screenshot of the game'), findsOneWidget);
    await h.finish();
    semantics.dispose();
  });
}
