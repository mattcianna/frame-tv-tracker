import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameProgressHeader', () {
    testWidgets('renders title, original title, attribution, and progress', (
      tester,
    ) async {
      await tester.pumpApp(
        const FrameProgressHeader(
          watchedEpisodes: 8,
          totalEpisodes: 10,
          title: 'Severance',
          originalTitle: 'Severance (Original)',
          attribution: 'Apple TV+ • 2022',
        ),
      );

      expect(find.text('Severance'), findsOneWidget);
      expect(find.text('Severance (Original)'), findsOneWidget);
      expect(find.text('Apple TV+ • 2022'), findsOneWidget);
      expect(find.text('80%'), findsOneWidget);
      expect(find.text('Ep. 8 of 10'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('renders watch providers and trailer button', (tester) async {
      var trailerPressed = false;

      await tester.pumpApp(
        FrameProgressHeader(
          watchedEpisodes: 4,
          totalEpisodes: 12,
          title: 'Frieren',
          watchProviders: const [Chip(label: Text('Crunchyroll'))],
          onTrailerPressed: () => trailerPressed = true,
        ),
      );

      expect(find.text('Crunchyroll'), findsOneWidget);
      expect(find.byIcon(Icons.play_circle_fill_rounded), findsOneWidget);

      await tester.tap(find.byIcon(Icons.play_circle_fill_rounded));
      expect(trailerPressed, isTrue);
    });

    testWidgets('renders continue button when label and callback provided', (
      tester,
    ) async {
      var continuePressed = false;

      await tester.pumpApp(
        FrameProgressHeader(
          watchedEpisodes: 4,
          totalEpisodes: 10,
          title: 'Breaking Bad',
          continueEpisodeLabel: 'Continue S1E5',
          onContinuePressed: () => continuePressed = true,
        ),
      );

      expect(find.text('Continue S1E5'), findsOneWidget);

      await tester.tap(find.text('Continue S1E5'));
      expect(continuePressed, isTrue);
    });

    testWidgets('progress semantics live region exposes accessible text', (
      tester,
    ) async {
      await tester.pumpApp(
        const FrameProgressHeader(
          watchedEpisodes: 5,
          totalEpisodes: 10,
          title: 'Succession',
        ),
      );

      final liveRegionFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.liveRegion == true &&
            widget.properties.label == '50% complete, 5 of 10 episodes watched',
      );
      expect(liveRegionFinder, findsOneWidget);
    });

    testWidgets('renders cleanly at 200% text scaling', (tester) async {
      await tester.pumpApp(
        const FrameProgressHeader(
          watchedEpisodes: 2,
          totalEpisodes: 8,
          title: 'A Very Long Show Title At 200% Font Scale',
          originalTitle: 'Original Kanji Title',
          attribution: 'Network Attribution',
          continueEpisodeLabel: 'Continue S1E3',
        ),
        textScaler: const TextScaler.linear(2),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders airStatusChip alongside statusChip in header', (
      tester,
    ) async {
      await tester.pumpApp(
        const FrameProgressHeader(
          watchedEpisodes: 3,
          totalEpisodes: 10,
          title: 'Severance',
          statusChip: Text('Watching'),
          airStatusChip: Text('Ongoing'),
        ),
      );

      expect(find.text('Watching'), findsOneWidget);
      expect(find.text('Ongoing'), findsOneWidget);
    });
  });
}
