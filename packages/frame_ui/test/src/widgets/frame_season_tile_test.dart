import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameSeasonTile', () {
    testWidgets('renders season title, progress summary, and child rows', (
      tester,
    ) async {
      var seasonMarked = false;

      await tester.pumpApp(
        FrameSeasonTile(
          seasonTitle: 'Season 1',
          progressSummary: '8/10 episodes watched',
          isAllWatched: false,
          initiallyExpanded: true,
          onMarkSeasonWatched: () => seasonMarked = true,
          children: const [Text('Episode 1 Row'), Text('Episode 2 Row')],
        ),
      );

      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('8/10 episodes watched'), findsOneWidget);
      expect(find.text('Episode 1 Row'), findsOneWidget);
      expect(find.text('Episode 2 Row'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.check_circle_outline_rounded));
      expect(seasonMarked, isTrue);
    });

    testWidgets('renders filled check icon when isAllWatched is true', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameSeasonTile(
          seasonTitle: 'Season 2',
          progressSummary: '10/10 episodes watched',
          isAllWatched: true,
          onMarkSeasonWatched: () {},
          children: const [],
        ),
      );

      expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    });

    testWidgets('action button meets >= 48dp minimum touch target', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameSeasonTile(
          seasonTitle: 'Specials / OVAs',
          progressSummary: '2 episodes',
          isAllWatched: false,
          onMarkSeasonWatched: () {},
          children: const [],
        ),
      );

      final iconButtonFinder = find.byType(IconButton);
      expect(iconButtonFinder, findsOneWidget);
      final size = tester.getSize(iconButtonFinder);
      expect(size.width, greaterThanOrEqualTo(kFrameMinTouchTarget));
      expect(size.height, greaterThanOrEqualTo(kFrameMinTouchTarget));
    });
  });
}
