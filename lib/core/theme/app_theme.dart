import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter/material.dart';

/// SudaCare's shared look: deep-teal brand (the launcher icon's #166D6F) with
/// a warm amber accent (the heartbeat dot on the splash), soft tinted
/// surfaces, rounded cards with a hairline border and a gentle shadow, and
/// confident filled buttons. This file is kept identical in sudacare and
/// sudacare-technician so both apps read as one product — change both
/// together.
class AppTheme {
  AppTheme._();

  static const primary = Color(0xFF166D6F);
  static const primaryDark = Color(0xFF0B4F51);
  static const accent = Color(0xFFF2B134);
  static const background = Color(0xFFF1F6F5);
  static const border = Color(0xFFDDE8E6);
  static const ink = Color(0xFF12302F);
  static const mutedInk = Color(0xFF5B7472);

  static const success = Color(0xFF1E9E6A);
  static const warning = Color(0xFFE59A12);
  static const danger = Color(0xFFD64545);
  static const info = Color(0xFF2B7BB9);

  static const _radius = 18.0;

  static ColorScheme get _scheme => ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.light,
      ).copyWith(
        primary: primary,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFD3EBE9),
        onPrimaryContainer: primaryDark,
        secondary: accent,
        onSecondary: ink,
        // Tonal buttons draw from the secondary container; keep them teal-tinted
        // (amber stays reserved for the accent: FAB, badges, highlights).
        secondaryContainer: const Color(0xFFD3EBE9),
        onSecondaryContainer: primaryDark,
        surface: Colors.white,
        onSurface: ink,
        onSurfaceVariant: mutedInk,
        outline: border,
        outlineVariant: border,
        error: danger,
      );

  static TextTheme get _text {
    const base = TextStyle(color: ink);
    return TextTheme(
      headlineSmall: base.copyWith(fontSize: 24, fontWeight: FontWeight.w800, height: 1.25),
      titleLarge: base.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
      titleMedium: base.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
      titleSmall: base.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
      bodyLarge: base.copyWith(fontSize: 16, height: 1.45),
      bodyMedium: base.copyWith(fontSize: 14, height: 1.45),
      bodySmall: base.copyWith(fontSize: 12, height: 1.4, color: mutedInk),
      labelLarge: base.copyWith(fontSize: 15, fontWeight: FontWeight.w700),
    );
  }

  static ThemeData get light {
    final scheme = _scheme;
    OutlineInputBorder inputBorder(Color color, [double width = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: _text,
      scaffoldBackgroundColor: background,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        centerTitle: true,
        titleTextStyle: _text.titleLarge!.copyWith(color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white),
        actionsIconTheme: const IconThemeData(color: Colors.white),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
        ),
      ),
      // Tabs sit on the teal app bar, so they must be light-on-teal.
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: accent,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: _text.titleSmall!.copyWith(color: Colors.white),
        unselectedLabelStyle: _text.titleSmall!.copyWith(color: Colors.white70, fontWeight: FontWeight.w500),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        surfaceTintColor: Colors.transparent,
        shadowColor: primaryDark.withValues(alpha: 0.12),
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: const BorderSide(color: border),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: primary.withValues(alpha: 0.25),
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          textStyle: _text.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          textStyle: _text.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primary,
          minimumSize: const Size.fromHeight(54),
          textStyle: _text.labelLarge,
          side: const BorderSide(color: primary, width: 1.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: _text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: inputBorder(border),
        enabledBorder: inputBorder(border),
        focusedBorder: inputBorder(primary, 1.8),
        errorBorder: inputBorder(danger),
        focusedErrorBorder: inputBorder(danger, 1.8),
        labelStyle: const TextStyle(color: mutedInk),
        hintStyle: TextStyle(color: mutedInk.withValues(alpha: 0.7)),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? Colors.white : const Color(0xFF9DB2B0)),
        trackColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? primary : const Color(0xFFDCE6E5)),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: primaryDark,
          foregroundColor: mutedInk,
          side: const BorderSide(color: border),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white,
        selectedColor: scheme.primaryContainer,
        side: const BorderSide(color: border),
        shape: const StadiumBorder(),
        labelStyle: _text.bodyMedium,
      ),
      dividerTheme: const DividerThemeData(color: border, space: 1, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: primary),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: ink,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: _text.bodyMedium!.copyWith(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        titleTextStyle: _text.titleMedium,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: scheme.primaryContainer,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}
