import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameEmptyState', () {
    testWidgets('renders title, description, and handles action button', (
      tester,
    ) async {
      var actionTriggered = false;

      await tester.pumpApp(
        FrameEmptyState(
          title: 'No Shows In Library',
          description: 'Search for TV shows and anime to start tracking.',
          actionLabel: 'Discover Shows',
          onActionPressed: () => actionTriggered = true,
        ),
      );

      expect(find.text('No Shows In Library'), findsOneWidget);
      expect(
        find.text('Search for TV shows and anime to start tracking.'),
        findsOneWidget,
      );
      expect(find.text('Discover Shows'), findsOneWidget);

      await tester.tap(find.text('Discover Shows'));
      expect(actionTriggered, isTrue);
    });

    testWidgets('uses fallbackIcon when provided', (tester) async {
      await tester.pumpApp(
        const FrameEmptyState(
          title: 'Empty History',
          description: 'Your watch history will appear here.',
          fallbackIcon: Icons.history_rounded,
        ),
      );

      expect(find.byIcon(Icons.history_rounded), findsOneWidget);
      expect(find.byType(FilledButton), findsNothing);
    });
  });
}
