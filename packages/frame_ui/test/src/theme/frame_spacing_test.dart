import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

void main() {
  group('FrameSpacing', () {
    test('default scale tokens adhere to 8dp grid with 4dp micro steps', () {
      const spacing = FrameSpacing();

      expect(spacing.xxs, equals(4.0));
      expect(spacing.xs, equals(8.0));
      expect(spacing.sm, equals(12.0));
      expect(spacing.md, equals(16.0));
      expect(spacing.lg, equals(24.0));
      expect(spacing.xlg, equals(32.0));
      expect(spacing.xxlg, equals(48.0));
    });

    test('directional EdgeInsets helpers return correct values', () {
      const spacing = FrameSpacing();

      expect(
        spacing.horizontalMd,
        equals(const EdgeInsetsDirectional.symmetric(horizontal: 16)),
      );
      expect(
        spacing.verticalSm,
        equals(const EdgeInsetsDirectional.symmetric(vertical: 12)),
      );
      expect(spacing.allLg, equals(const EdgeInsetsDirectional.all(24)));
      expect(
        spacing.screenMargin,
        equals(const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 16)),
      );
      expect(spacing.cardPadding, equals(const EdgeInsetsDirectional.all(12)));
    });

    test('copyWith and lerp function as expected', () {
      const spacing1 = FrameSpacing();
      final spacing2 = spacing1.copyWith(md: 20);

      expect(spacing2.md, equals(20.0));
      expect(spacing2.xs, equals(8.0));

      final mid = spacing1.lerp(spacing2, 0.5);
      expect(mid.md, equals(18.0));
      expect(spacing1.lerp(null, 0.5), equals(spacing1));
    });
  });
}
