import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameThemeX', () {
    testWidgets('exposes colorScheme, textTheme, frameColors, and spacing', (
      tester,
    ) async {
      late ColorScheme colorScheme;
      late TextTheme textTheme;
      late FrameColors frameColors;
      late FrameSpacing frameSpacing;
      late bool isDarkMode;

      await tester.pumpApp(
        Builder(
          builder: (context) {
            colorScheme = context.colorScheme;
            textTheme = context.textTheme;
            frameColors = context.frameColors;
            frameSpacing = context.frameSpacing;
            isDarkMode = context.isDarkMode;
            return const SizedBox();
          },
        ),
        theme: FrameTheme.light,
      );

      expect(colorScheme.primary, equals(const Color(0xFFB45309)));
      expect(textTheme.titleMedium, isNotNull);
      expect(frameColors.watching, equals(const Color(0xFFB45309)));
      expect(frameSpacing.md, equals(16.0));
      expect(isDarkMode, isFalse);
    });

    testWidgets('detects dark mode correctly', (tester) async {
      var isDark = false;

      await tester.pumpApp(
        Builder(
          builder: (context) {
            isDark = context.isDarkMode;
            return const SizedBox();
          },
        ),
        theme: FrameTheme.dark,
      );

      expect(isDark, isTrue);
    });
  });
}
