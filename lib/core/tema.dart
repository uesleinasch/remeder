import 'package:flutter/material.dart';

ThemeData temaRemeder() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0B6E4F),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFB2F0CF),
    onPrimaryContainer: Color(0xFF00210F),
    secondary: Color(0xFF4D6357),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFD0E8D8),
    onSecondaryContainer: Color(0xFF0B1F14),
    error: Color(0xFFB3261E),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFF9DEDC),
    onErrorContainer: Color(0xFF410E0B),
    surface: Color(0xFFF6FBF5),
    onSurface: Color(0xFF171D19),
    onSurfaceVariant: Color(0xFF404943),
    outline: Color(0xFF6F7971),
    outlineVariant: Color(0xFFDDE5DD),
    surfaceContainerLow: Color(0xFFEAF0EA),
    surfaceContainer: Color(0xFFEAF0EA),
    surfaceContainerHighest: Color(0xFFDDE5DD),
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  TextStyle? t(TextStyle? s, double size, [FontWeight w = FontWeight.w400]) =>
      s?.copyWith(fontSize: size, fontWeight: w, height: 1.3);
  final tt = base.textTheme;
  const verde = Color(0xFF0B6E4F);
  const contorno = Color(0xFF6F7971);
  return base.copyWith(
    textTheme: tt.copyWith(
      headlineMedium: t(tt.headlineMedium, 30, FontWeight.w500),
      headlineSmall: t(tt.headlineSmall, 26, FontWeight.w500),
      titleLarge: t(tt.titleLarge, 24, FontWeight.w500),
      titleMedium: t(tt.titleMedium, 19, FontWeight.w500),
      bodyLarge: t(tt.bodyLarge, 19),
      bodyMedium: t(tt.bodyMedium, 16),
      labelLarge: t(tt.labelLarge, 21, FontWeight.w500),
      labelMedium: t(tt.labelMedium, 15, FontWeight.w500),
      labelSmall: t(tt.labelSmall, 14, FontWeight.w500),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 64)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        foregroundColor: verde,
        side: const BorderSide(color: contorno, width: 2),
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, 56),
        textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      extendedSizeConstraints: const BoxConstraints.tightFor(height: 64),
      extendedPadding: const EdgeInsets.symmetric(horizontal: 24),
      extendedTextStyle: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFB2F0CF),
      foregroundColor: Color(0xFF00210F),
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w500,
        color: Color(0xFF00210F),
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: const Color(0xFFEAF0EA),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      backgroundColor: const Color(0xFFEAF0EA),
      indicatorColor: const Color(0xFFB2F0CF),
      labelTextStyle: WidgetStatePropertyAll(
        const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Color(0xFF171D19),
        ),
      ),
      iconTheme: const WidgetStatePropertyAll(IconThemeData(size: 28)),
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
