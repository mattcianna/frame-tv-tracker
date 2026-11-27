import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameBulkWatchSheet', () {
    testWidgets('renders title, message, and calls onConfirm / onCancel', (
      tester,
    ) async {
      var confirmed = false;
      var cancelled = false;

      await tester.pumpApp(
        FrameBulkWatchSheet(
          targetEpisodeKey: 'S1E5',
          affectedCount: 5,
          titleText: 'Mark Previous as Watched?',
          messageText:
              'This will mark all 5 previous episodes up to S1E5 as watched.',
          confirmButtonText: 'Mark Watched',
          cancelButtonText: 'Cancel',
          onConfirm: () => confirmed = true,
          onCancel: () => cancelled = true,
        ),
      );

      expect(find.text('Mark Previous as Watched?'), findsOneWidget);
      expect(
        find.text(
          'This will mark all 5 previous episodes up to S1E5 as watched.',
        ),
        findsOneWidget,
      );
      expect(find.text('Mark Watched (5)'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);

      await tester.tap(find.text('Mark Watched (5)'));
      expect(confirmed, isTrue);

      await tester.tap(find.text('Cancel'));
      expect(cancelled, isTrue);
    });

    testWidgets('shows loading indicator when isLoading is true', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameBulkWatchSheet(
          targetEpisodeKey: 'S1E5',
          affectedCount: 5,
          titleText: 'Marking...',
          messageText: 'Please wait',
          confirmButtonText: 'Confirm',
          cancelButtonText: 'Cancel',
          isLoading: true,
          onConfirm: () {},
          onCancel: () {},
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('FrameBulkWatchSheet.show opens modal bottom sheet', (
      tester,
    ) async {
      await tester.pumpApp(
        Builder(
          builder: (context) => FilledButton(
            onPressed: () => FrameBulkWatchSheet.show(
              context,
              targetEpisodeKey: 'S1E4',
              affectedCount: 4,
              titleText: 'Modal Sheet Title',
              messageText: 'Modal Message',
              confirmButtonText: 'Confirm',
              cancelButtonText: 'Cancel',
              onConfirm: () {},
            ),
            child: const Text('Open Sheet'),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Modal Sheet Title'), findsOneWidget);
    });
  });
}
