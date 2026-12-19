import 'package:flutter/material.dart';

class AppTheme {
  static final lightTheme = _build(Brightness.light);
  static final darkTheme = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    final colors =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFF015E53),
          brightness: brightness,
        ).copyWith(
          primary: dark ? const Color(0xFF78E0CE) : const Color(0xFF015E53),
          onPrimary: dark ? const Color(0xFF00382F) : Colors.white,
          surface: dark ? const Color(0xFF1C2631) : Colors.white,
          onSurface: dark ? const Color(0xFFF1F5F9) : const Color(0xFF172534),
          onSurfaceVariant: dark
              ? const Color(0xFFC3CEDA)
              : const Color(0xFF4D6072),
          surfaceContainerLow: dark
              ? const Color(0xFF202D3A)
              : const Color(0xFFF0F4F7),
          surfaceContainerHighest: dark
              ? const Color(0xFF2C3B49)
              : const Color(0xFFE7EEF3),
          outline: dark ? const Color(0xFF8295A7) : const Color(0xFF718397),
          outlineVariant: dark
              ? const Color(0xFF46596A)
              : const Color(0xFFCCD6DF),
        );
    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: dark
          ? const Color(0xFF101820)
          : const Color(0xFFF2F5F8),
      dividerColor: colors.outlineVariant,
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 5,
        shadowColor: dark
            ? Colors.white.withValues(alpha: 0.15)
            : Colors.black.withValues(alpha: 0.25),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surfaceContainerLow,
        labelStyle: TextStyle(color: colors.onSurfaceVariant),
        hintStyle: TextStyle(color: colors.onSurfaceVariant),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colors.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.outline),
          minimumSize: const Size(48, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        menuPadding: const EdgeInsets.all(6),
        iconColor: colors.onSurfaceVariant,
        textStyle: TextStyle(color: colors.onSurface, fontSize: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.outlineVariant),
        ),
      ),
    );
  }
}
