import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameProfileAvatar', () {
    test('resolveIcon maps standard icon keys correctly', () {
      expect(
        FrameProfileAvatar.resolveIcon('movie'),
        equals(Icons.movie_rounded),
      );
      expect(FrameProfileAvatar.resolveIcon('tv'), equals(Icons.tv_rounded));
      expect(
        FrameProfileAvatar.resolveIcon('anime'),
        equals(Icons.auto_awesome_rounded),
      );
      expect(
        FrameProfileAvatar.resolveIcon('star'),
        equals(Icons.star_rounded),
      );
      expect(
        FrameProfileAvatar.resolveIcon('bolt'),
        equals(Icons.bolt_rounded),
      );
      expect(
        FrameProfileAvatar.resolveIcon('face'),
        equals(Icons.face_rounded),
      );
      expect(
        FrameProfileAvatar.resolveIcon('unknown'),
        equals(Icons.person_rounded),
      );
    });

    testWidgets('renders avatar with custom icon and handles tap', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpApp(
        FrameProfileAvatar(
          name: 'Matteo',
          avatarIconKey: 'tv',
          avatarColor: const Color(0xFFB45309),
          onTap: () => tapped = true,
        ),
      );

      expect(find.byIcon(Icons.tv_rounded), findsOneWidget);

      await tester.tap(find.byType(FrameProfileAvatar));
      expect(tapped, isTrue);
    });

    testWidgets('renders kids badge when isKids is true', (tester) async {
      await tester.pumpApp(
        const FrameProfileAvatar(
          name: 'Kids Profile',
          isKids: true,
          avatarIconKey: 'star',
        ),
      );

      expect(find.text('KIDS'), findsOneWidget);
    });

    testWidgets('renders in showLabel mode with name and badge', (
      tester,
    ) async {
      await tester.pumpApp(
        const FrameProfileAvatar(
          name: 'Partner',
          showLabel: true,
          isSelected: true,
        ),
      );

      expect(find.text('Partner'), findsOneWidget);
    });

    testWidgets('meets >= 48dp minimum touch target', (tester) async {
      await tester.pumpApp(FrameProfileAvatar(name: 'Matteo', onTap: () {}));

      final size = tester.getSize(find.byType(FrameProfileAvatar));
      expect(size.width, greaterThanOrEqualTo(kFrameMinTouchTarget));
      expect(size.height, greaterThanOrEqualTo(kFrameMinTouchTarget));
    });

    testWidgets('passes a11y guidelines in light and dark themes', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      for (final theme in [FrameTheme.light, FrameTheme.dark]) {
        await tester.pumpApp(
          FrameProfileAvatar(
            name: 'Accessible Profile',
            isKids: true,
            isSelected: true,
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
