import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

void main() {
  group('FrameTheme', () {
    test('light theme has expected Material 3 and Frame configurations', () {
      final theme = FrameTheme.light;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, equals(Brightness.light));
      expect(theme.colorScheme.primary, equals(const Color(0xFFB45309)));
      expect(theme.scaffoldBackgroundColor, equals(const Color(0xFFFAF7F2)));
      expect(theme.materialTapTargetSize, equals(MaterialTapTargetSize.padded));

      final frameColors = theme.extension<FrameColors>();
      expect(frameColors, isNotNull);
      expect(frameColors?.watching, equals(const Color(0xFFB45309)));
      expect(frameColors?.animeAccent, equals(const Color(0xFFDB2777)));

      final frameSpacing = theme.extension<FrameSpacing>();
      expect(frameSpacing, isNotNull);

      expect(theme.appBarTheme.elevation, equals(0));
      expect(theme.cardTheme.elevation, equals(0));
      expect(
        theme.filledButtonTheme.style?.minimumSize?.resolve({}),
        equals(const Size(double.infinity, 48)),
      );
      expect(
        theme.iconButtonTheme.style?.minimumSize?.resolve({}),
        equals(const Size(48, 48)),
      );
    });

    test('dark theme has expected Material 3 and Frame configurations', () {
      final theme = FrameTheme.dark;

      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, equals(Brightness.dark));
      expect(theme.colorScheme.primary, equals(const Color(0xFFFBBF24)));
      expect(theme.scaffoldBackgroundColor, equals(const Color(0xFF0B0D12)));

      final frameColors = theme.extension<FrameColors>();
      expect(frameColors, isNotNull);
      expect(frameColors?.watching, equals(const Color(0xFFFBBF24)));
      expect(frameColors?.animeAccent, equals(const Color(0xFFF472B6)));
    });

    test('navigationBarTheme iconTheme resolves selection states', () {
      final theme = FrameTheme.light;
      final navTheme = theme.navigationBarTheme;

      final selectedIcon = navTheme.iconTheme?.resolve({WidgetState.selected});
      expect(selectedIcon?.color, equals(theme.colorScheme.primary));

      final unselectedIcon = navTheme.iconTheme?.resolve({});
      expect(unselectedIcon?.color, equals(theme.colorScheme.onSurfaceVariant));
    });

    testWidgets('FramePageTransitionsBuilder respects disableAnimations', (
      tester,
    ) async {
      const builder = FramePageTransitionsBuilder();
      const testChild = Text('Target');
      Widget? builtWidget;

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: Builder(
              builder: (context) {
                final route = MaterialPageRoute<void>(
                  builder: (_) => const SizedBox(),
                );
                return builtWidget = builder.buildTransitions<void>(
                  route,
                  context,
                  kAlwaysCompleteAnimation,
                  kAlwaysDismissedAnimation,
                  testChild,
                );
              },
            ),
          ),
        ),
      );

      expect(builtWidget, same(testChild));
    });
  });
}
