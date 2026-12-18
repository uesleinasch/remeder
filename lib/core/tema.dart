import 'package:flutter/material.dart';

final botaoDeCard = OutlinedButton.styleFrom(minimumSize: const Size(64, 48));
final botaoContornoAlto = OutlinedButton.styleFrom(
  minimumSize: const Size(64, 64),
);
final botaoDeDialogo = TextButton.styleFrom(
  minimumSize: const Size(48, 48),
  padding: const EdgeInsets.symmetric(horizontal: 12),
);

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
    tertiaryContainer: Color(0xFFFFDDB3),
    onTertiaryContainer: Color(0xFF171D19),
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
    inverseSurface: Color(0xFF2D322E),
    onInverseSurface: Color(0xFFFFFFFF),
    inversePrimary: Color(0xFF9BD5B4),
  );
  // Geometria vazia: a do M3 (Typography.englishLike2021) injeta height e letterSpacing
  // em todo estilo no Theme.of; o CSS do mockup usa line-height e letter-spacing "normal".
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    typography: Typography.material2021(
      englishLike: const TextTheme(),
      dense: const TextTheme(),
      tall: const TextTheme(),
    ),
  );
  TextStyle t(TextStyle? s, double size, [FontWeight w = FontWeight.w400]) =>
      TextStyle(
        color: scheme.onSurface,
        fontFamily: s?.fontFamily,
        fontFamilyFallback: s?.fontFamilyFallback,
        textBaseline: TextBaseline.alphabetic,
        decoration: s?.decoration,
        fontSize: size,
        fontWeight: w,
      );
  final tt = base.textTheme.copyWith(
    displayLarge: t(base.textTheme.displayLarge, 57),
    displayMedium: t(base.textTheme.displayMedium, 45),
    headlineLarge: t(base.textTheme.headlineLarge, 32),
    bodySmall: t(base.textTheme.bodySmall, 16),
    displaySmall: t(base.textTheme.displaySmall, 34, FontWeight.w500),
    headlineMedium: t(base.textTheme.headlineMedium, 30, FontWeight.w500),
    headlineSmall: t(base.textTheme.headlineSmall, 26, FontWeight.w500),
    titleLarge: t(base.textTheme.titleLarge, 24, FontWeight.w500),
    titleMedium: t(base.textTheme.titleMedium, 19, FontWeight.w500),
    titleSmall: t(base.textTheme.titleSmall, 17),
    bodyLarge: t(base.textTheme.bodyLarge, 19),
    bodyMedium: t(base.textTheme.bodyMedium, 16),
    labelLarge: t(base.textTheme.labelLarge, 21, FontWeight.w500),
    labelMedium: t(base.textTheme.labelMedium, 15, FontWeight.w500),
    labelSmall: t(base.textTheme.labelSmall, 14, FontWeight.w500),
  );
  const icone = 28.0;
  // O InputDecorator reduz o rótulo flutuante a 0,75 do estilo; 14 / 0,75 dá o rótulo 14 do mockup.
  final rotulo = tt.labelSmall?.copyWith(
    fontSize: 14 / 0.75,
    fontWeight: FontWeight.w400,
    color: scheme.onSurfaceVariant,
  );
  final borda = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: Color(0xFF6F7971), width: 2),
  );
  return base.copyWith(
    textTheme: tt,
    iconTheme: IconThemeData(size: icone, color: scheme.onSurface),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 64),
        iconSize: icone,
        textStyle: tt.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 56),
        foregroundColor: scheme.primary,
        side: BorderSide(color: scheme.outline, width: 2),
        iconSize: icone,
        textStyle: tt.labelLarge?.copyWith(fontSize: 19),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(64, 56),
        iconSize: icone,
        textStyle: tt.labelLarge,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      extendedSizeConstraints: const BoxConstraints(minHeight: 64),
      extendedPadding: const EdgeInsets.symmetric(horizontal: 24),
      extendedIconLabelSpacing: 12,
      extendedTextStyle: tt.titleMedium,
      iconSize: icone,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
      centerTitle: false,
      iconTheme: const IconThemeData(size: icone),
      actionsIconTheme: const IconThemeData(size: icone),
      actionsPadding: const EdgeInsets.only(right: 4),
      titleTextStyle: tt.titleLarge?.copyWith(color: scheme.onPrimaryContainer),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: borda,
      enabledBorder: borda,
      focusedBorder: borda.copyWith(
        borderSide: BorderSide(color: scheme.primary, width: 2),
      ),
      errorBorder: borda.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      focusedErrorBorder: borda.copyWith(
        borderSide: BorderSide(color: scheme.error, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      labelStyle: rotulo,
      floatingLabelStyle: rotulo,
      floatingLabelBehavior: FloatingLabelBehavior.always,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.inverseSurface,
      contentTextStyle: tt.titleSmall?.copyWith(color: scheme.onInverseSurface),
      actionTextColor: scheme.inversePrimary,
      behavior: SnackBarBehavior.floating,
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actionOverflowThreshold: 1,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: scheme.surfaceContainer,
      titleTextStyle: tt.titleLarge?.copyWith(color: scheme.onSurface),
      contentTextStyle: tt.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      barrierColor: Colors.black.withValues(alpha: 0.32),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      backgroundColor: scheme.surfaceContainer,
      indicatorColor: scheme.primaryContainer,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (s) => tt.labelSmall?.copyWith(
          color: scheme.onSurface,
          fontWeight: s.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
        ),
      ),
      iconTheme: const WidgetStatePropertyAll(IconThemeData(size: icone)),
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
