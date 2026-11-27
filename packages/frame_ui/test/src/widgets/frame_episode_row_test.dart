import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameEpisodeRow', () {
    testWidgets('renders episodeKey, title, airDate, runtime, and toggle', (
      tester,
    ) async {
      var toggled = false;

      await tester.pumpApp(
        FrameEpisodeRow(
          episodeKey: 'S1E5',
          title: 'Ozymandias',
          airDate: 'Sep 15, 2013',
          runtime: '47m',
          onToggleWatched: () => toggled = true,
        ),
      );

      expect(find.text('S1E5 — Ozymandias'), findsOneWidget);
      expect(find.text('47m • Sep 15, 2013 • TMDB'), findsOneWidget);
      expect(
        find.byIcon(Icons.check_box_outline_blank_rounded),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.check_box_outline_blank_rounded));
      expect(toggled, isTrue);
    });

    testWidgets('renders absoluteEpisodeNumber for anime', (tester) async {
      await tester.pumpApp(
        FrameEpisodeRow(
          episodeKey: 'S1E12',
          absoluteEpisodeNumber: 128,
          title: 'A Real Hero',
          isWatched: true,
          onToggleWatched: () {},
        ),
      );

      expect(find.text('#128 • TMDB'), findsOneWidget);
      expect(find.byIcon(Icons.check_box_rounded), findsOneWidget);
    });

    testWidgets('triggers onOpenExternal and onMarkPreviousWatched', (
      tester,
    ) async {
      var externalOpened = false;
      var markPreviousCalled = false;

      await tester.pumpApp(
        FrameEpisodeRow(
          episodeKey: 'S1E3',
          title: 'Trial',
          onToggleWatched: () {},
          onOpenExternal: () => externalOpened = true,
          onMarkPreviousWatched: () => markPreviousCalled = true,
        ),
      );

      await tester.tap(find.byIcon(Icons.open_in_new_rounded));
      expect(externalOpened, isTrue);

      await tester.tap(find.byIcon(Icons.playlist_add_check_rounded));
      expect(markPreviousCalled, isTrue);
    });

    testWidgets('long press triggers onMarkPreviousWatched', (tester) async {
      var markPreviousCalled = false;

      await tester.pumpApp(
        FrameEpisodeRow(
          episodeKey: 'S2E4',
          title: 'The Box',
          onToggleWatched: () {},
          onMarkPreviousWatched: () => markPreviousCalled = true,
        ),
      );

      await tester.longPress(find.text('S2E4 — The Box'));
      expect(markPreviousCalled, isTrue);
    });

    testWidgets('reflows gracefully on narrow screen or 200% font scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(260, 600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpApp(
        FrameEpisodeRow(
          episodeKey: 'S1E10',
          title: 'Very Long Episode Title That Wraps Completely',
          runtime: '58m',
          airDate: 'Oct 20, 2024',
          onToggleWatched: () {},
          onOpenExternal: () {},
          onMarkPreviousWatched: () {},
        ),
        textScaler: const TextScaler.linear(2),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders upcoming badge when isUpcoming is true', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameEpisodeRow(
          episodeKey: 'S2E1',
          title: 'Future Episode',
          isUpcoming: true,
          upcomingBadgeLabel: 'Unaired',
          onToggleWatched: () {},
        ),
        theme: FrameTheme.light,
      );

      expect(find.text('Unaired'), findsOneWidget);

      await tester.pumpApp(
        FrameEpisodeRow(
          episodeKey: 'S2E2',
          title: 'Future Episode 2',
          isUpcoming: true,
          onToggleWatched: () {},
        ),
        theme: FrameTheme.dark,
      );

      expect(find.text('Unaired'), findsOneWidget);
    });
  });
}
