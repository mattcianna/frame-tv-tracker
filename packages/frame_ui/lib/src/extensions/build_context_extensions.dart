import 'package:flutter/material.dart';
import 'package:frame_ui/src/theme/frame_colors.dart';
import 'package:frame_ui/src/theme/frame_spacing.dart';

/// Extension methods on [BuildContext] providing streamlined access to
/// Frame theme tokens and Material 3 schemes.
extension FrameThemeX on BuildContext {
  /// Quick accessor to active Material [ColorScheme].
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Quick accessor to active Material [TextTheme].
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Domain-specific Frame semantic colors.
  ///
  /// Falls back to [FrameColors.light] if the extension is not registered.
  FrameColors get frameColors =>
      Theme.of(this).extension<FrameColors>() ?? FrameColors.light;

  /// RTL-safe spacing and padding tokens.
  ///
  /// Falls back to standard [FrameSpacing] if the extension is not registered.
  FrameSpacing get frameSpacing =>
      Theme.of(this).extension<FrameSpacing>() ?? const FrameSpacing();

  /// Whether the current theme is in dark mode.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
