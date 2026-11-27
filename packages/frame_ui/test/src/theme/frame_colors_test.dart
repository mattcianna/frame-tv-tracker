import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

void main() {
  group('FrameColors', () {
    test('light and dark presets provide required semantic colors', () {
      const light = FrameColors.light;
      const dark = FrameColors.dark;

      expect(light.watching, equals(const Color(0xFFB45309)));
      expect(light.animeAccent, equals(const Color(0xFFDB2777)));
      expect(light.cinemaBorder, equals(const Color(0xFFD6CEBE)));

      expect(dark.watching, equals(const Color(0xFFFBBF24)));
      expect(dark.animeAccent, equals(const Color(0xFFF472B6)));
      expect(dark.cinemaBorder, equals(const Color(0xFF2A3244)));
    });

    test('copyWith updates specified colors', () {
      const original = FrameColors.light;
      final modified = original.copyWith(
        watching: const Color(0xFF00FF00),
        animeAccent: const Color(0xFFFF00FF),
      );

      expect(modified.watching, equals(const Color(0xFF00FF00)));
      expect(modified.animeAccent, equals(const Color(0xFFFF00FF)));
      expect(modified.completed, equals(original.completed));
    });

    test('lerp smoothly interpolates between themes', () {
      const light = FrameColors.light;
      const dark = FrameColors.dark;

      final mid = light.lerp(dark, 0.5);
      expect(
        mid.watching,
        equals(Color.lerp(light.watching, dark.watching, 0.5)),
      );
      expect(light.lerp(null, 0.5), equals(light));
    });
  });
}
