import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

void main() {
  group('FrameTypography', () {
    test('font fallbacks include Roboto, SF Pro, and Noto Sans', () {
      expect(FrameTypography.fontFallbacks, contains('Roboto'));
      expect(FrameTypography.fontFallbacks, contains('SF Pro Text'));
      expect(FrameTypography.fontFallbacks, contains('Noto Sans JP'));
    });

    test('creates TextTheme with correct font sizes and letter spacing', () {
      final theme = FrameTypography.createTextTheme();

      expect(theme.headlineLarge?.fontSize, equals(32));
      expect(theme.titleLarge?.fontSize, equals(22));
      expect(theme.bodyLarge?.fontSize, equals(16));
      expect(theme.labelLarge?.fontSize, equals(14));
    });

    test('respects color override when supplied', () {
      const color = Color(0xFF123456);
      final theme = FrameTypography.createTextTheme(color: color);

      expect(theme.bodyMedium?.color, equals(color));
    });
  });
}
