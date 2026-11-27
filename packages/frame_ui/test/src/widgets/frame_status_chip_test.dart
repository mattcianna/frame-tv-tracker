import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameStatusChip', () {
    test('canonical enum converts to and from Firestore strings', () {
      expect(FrameWatchStatus.watching.firestoreValue, equals('Watching'));
      expect(
        FrameWatchStatus.planToWatch.firestoreValue,
        equals('Plan to Watch'),
      );
      expect(FrameWatchStatus.completed.firestoreValue, equals('Completed'));
      expect(FrameWatchStatus.onHold.firestoreValue, equals('On Hold'));
      expect(FrameWatchStatus.dropped.firestoreValue, equals('Dropped'));

      expect(
        FrameWatchStatus.fromFirestoreValue('Watching'),
        equals(FrameWatchStatus.watching),
      );
      expect(
        FrameWatchStatus.fromFirestoreValue('Unknown'),
        equals(FrameWatchStatus.planToWatch),
      );
    });

    testWidgets('renders label and indicator dot in non-interactive mode', (
      tester,
    ) async {
      await tester.pumpApp(
        const FrameStatusChip(
          status: FrameWatchStatus.watching,
          label: 'Watching',
        ),
      );

      expect(find.text('Watching'), findsOneWidget);
      expect(find.byType(InkWell), findsNothing);
    });

    testWidgets('renders check icon when isSelected is true', (tester) async {
      await tester.pumpApp(
        const FrameStatusChip(
          status: FrameWatchStatus.completed,
          label: 'Completed',
          isSelected: true,
        ),
      );

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets(
      'handles tap callback and satisfies >= 48dp minimum touch target',
      (tester) async {
        var tapped = false;

        await tester.pumpApp(
          FrameStatusChip(
            status: FrameWatchStatus.planToWatch,
            label: 'Plan to Watch',
            onTap: () => tapped = true,
          ),
        );

        final chipSize = tester.getSize(find.byType(FrameStatusChip));
        expect(chipSize.height, greaterThanOrEqualTo(kFrameMinTouchTarget));
        expect(chipSize.width, greaterThanOrEqualTo(kFrameMinTouchTarget));

        await tester.tap(find.text('Plan to Watch'));
        expect(tapped, isTrue);
      },
    );

    testWidgets('passes a11y guidelines in light and dark themes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      for (final theme in [FrameTheme.light, FrameTheme.dark]) {
        await tester.pumpApp(
          FrameStatusChip(
            status: FrameWatchStatus.onHold,
            label: 'On Hold',
            onTap: () {},
          ),
          theme: theme,
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      handle.dispose();
    });
  });
}
