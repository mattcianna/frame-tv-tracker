import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frame_ui/src/constants/frame_brand.dart';
import 'package:frame_ui/src/theme/frame_colors.dart';
import 'package:frame_ui/src/theme/frame_spacing.dart';
import 'package:frame_ui/src/theme/frame_typography.dart';

/// Factory and assembly for Frame Material 3 themes
/// ("Cinema Slate & Electric Amber").
///
/// Implements both Light ("Daylight Ticket Cream") and Dark ("Theater OLED")
/// visual styles with WCAG 2.2 AA compliant contrast ratios.
abstract class FrameTheme {
  /// Assembles the complete Light ThemeData ("Daylight Ticket Cream").
  static ThemeData get light {
    const baseColorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFFB45309), // Electric Amber
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFFEF3C7),
      onPrimaryContainer: Color(0xFF451A03),
      secondary: Color(0xFF334155), // Slate
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFE2E8F0),
      onSecondaryContainer: Color(0xFF0F172A),
      tertiary: Color(0xFF0F766E), // Teal
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFCCFBF1),
      onTertiaryContainer: Color(0xFF115E59),
      error: Color(0xFFB91C1C),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFEE2E2),
      onErrorContainer: Color(0xFF7F1D1D),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xFF10131A), // Cinema Slate Ink
      onSurfaceVariant: Color(0xFF4B5563),
      surfaceContainer: Color(0xFFF3EFE6), // Container
      surfaceContainerHigh: Color(0xFFEBE5D8),
      surfaceContainerHighest: Color(0xFFE2DBCC),
      surfaceContainerLow: Color(0xFFF7F3EB),
      surfaceContainerLowest: Color(0xFFFAF7F2), // Canvas
      outline: Color(0xFF736A5C),
      outlineVariant: Color(0xFFD6CEBE),
    );

    return _buildTheme(
      colorScheme: baseColorScheme,
      frameColors: FrameColors.light,
      systemOverlay: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: const Color(0xFFFAF7F2),
      ),
    );
  }

  /// Assembles the complete Dark ThemeData ("Theater OLED").
  static ThemeData get dark {
    const baseColorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFFFBBF24), // Electric Amber
      onPrimary: Color(0xFF271500),
      primaryContainer: Color(0xFF78350F),
      onPrimaryContainer: Color(0xFFFEF3C7),
      secondary: Color(0xFF94A3B8), // Slate
      onSecondary: Color(0xFF0F172A),
      secondaryContainer: Color(0xFF1E293B),
      onSecondaryContainer: Color(0xFFF1F5F9),
      tertiary: Color(0xFF2DD4BF), // Teal
      onTertiary: Color(0xFF042F2E),
      tertiaryContainer: Color(0xFF115E59),
      onTertiaryContainer: Color(0xFFCCFBF1),
      error: Color(0xFFF87171),
      onError: Color(0xFF450A0A),
      errorContainer: Color(0xFF991B1B),
      onErrorContainer: Color(0xFFFEE2E2),
      surface: Color(0xFF141821),
      onSurface: Color(0xFFF5F3EE), // Theater Ink
      onSurfaceVariant: Color(0xFF9CA3AF),
      surfaceContainer: Color(0xFF1B202C), // Container
      surfaceContainerHigh: Color(0xFF222838),
      surfaceContainerHighest: Color(0xFF2A3244),
      surfaceContainerLow: Color(0xFF0F131A),
      surfaceContainerLowest: Color(0xFF0B0D12), // Canvas OLED
      outline: Color(0xFF7E8BA3),
      outlineVariant: Color(0xFF2A3244),
    );

    return _buildTheme(
      colorScheme: baseColorScheme,
      frameColors: FrameColors.dark,
      systemOverlay: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: const Color(0xFF0B0D12),
      ),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required FrameColors frameColors,
    required SystemUiOverlayStyle systemOverlay,
  }) {
    const spacing = FrameSpacing();
    final textTheme = FrameTypography.createTextTheme(
      color: colorScheme.onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surfaceContainerLowest,
      textTheme: textTheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FramePageTransitionsBuilder(),
          TargetPlatform.iOS: FramePageTransitionsBuilder(),
          TargetPlatform.macOS: FramePageTransitionsBuilder(),
          TargetPlatform.windows: FramePageTransitionsBuilder(),
          TargetPlatform.linux: FramePageTransitionsBuilder(),
          TargetPlatform.fuchsia: FramePageTransitionsBuilder(),
        },
      ),
      extensions: [frameColors, spacing],
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surfaceContainerLowest,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: colorScheme.primary,
        centerTitle: false,
        systemOverlayStyle: systemOverlay,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
          fontFamilyFallback: FrameTypography.fontFallbacks,
        ),
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surface,
        elevation: 0,
        margin: EdgeInsetsDirectional.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        disabledColor: colorScheme.surfaceContainerHighest,
        selectedColor: colorScheme.primaryContainer,
        secondarySelectedColor: colorScheme.primary,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurface,
          fontFamilyFallback: FrameTypography.fontFallbacks,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusDirectional.circular(8),
          side: BorderSide(color: colorScheme.outlineVariant, width: 0.5),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(kFrameMinTouchTarget, kFrameMinTouchTarget),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(kFrameMinTouchTarget, kFrameMinTouchTarget),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(kFrameMinTouchTarget, kFrameMinTouchTarget),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(double.infinity, kFrameMinTouchTarget),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
            fontFamilyFallback: FrameTypography.fontFallbacks,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        backgroundColor: colorScheme.surface,
        elevation: 0,
        indicatorColor: colorScheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: colorScheme.primary, size: 24);
          }
          return IconThemeData(color: colorScheme.onSurfaceVariant, size: 24);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainer,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(
          color: colorScheme.onSurfaceVariant,
          fontSize: 14,
          fontFamilyFallback: FrameTypography.fontFallbacks,
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
    );
  }
}

/// Page transitions builder that respects reduced motion preferences.
class FramePageTransitionsBuilder extends PageTransitionsBuilder {
  /// Creates a [FramePageTransitionsBuilder].
  const new();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }
    return const ZoomPageTransitionsBuilder().buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
