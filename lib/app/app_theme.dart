import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';

class AppTheme {
  static const List<FontFeature> tabularFeatures = [
    FontFeature.tabularFigures(),
  ];

  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.canalLight,
      brightness: Brightness.light,
    );
    final scheme = baseScheme.copyWith(
      primary: AppColors.canalLight,
      onPrimary: Colors.white,
      primaryContainer: AppColors.canalLightSoft,
      onPrimaryContainer: AppColors.lightPrimaryInk,
      secondary: const Color(0xFF287C85),
      onSecondary: Colors.white,
      secondaryContainer: AppColors.canalLightTint,
      onSecondaryContainer: AppColors.lightPrimaryInk,
      tertiary: AppColors.violetLight,
      tertiaryContainer: AppColors.scheduleVioletLight,
      onTertiaryContainer: AppColors.lightPrimaryInk,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightPrimaryInk,
      surfaceContainerLowest: AppColors.lightCanvas,
      surfaceContainerLow: AppColors.lightSurfaceSubtle,
      surfaceContainerHigh: const Color(0xFFDCE7E4),
      outlineVariant: AppColors.lightBorder,
      onSurfaceVariant: AppColors.lightMutedText,
      error: AppColors.errorLight,
      onError: Colors.white,
    );
    return _buildTheme(scheme, isDark: false);
  }

  static ThemeData dark() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.canalDark,
      brightness: Brightness.dark,
    );
    final scheme = baseScheme.copyWith(
      primary: AppColors.canalDark,
      onPrimary: AppColors.darkCanvas,
      primaryContainer: AppColors.canalDarkSoft,
      onPrimaryContainer: AppColors.darkPrimaryInk,
      secondary: AppColors.canalDarkGlow,
      onSecondary: AppColors.darkCanvas,
      secondaryContainer: AppColors.darkElevated,
      onSecondaryContainer: AppColors.darkPrimaryInk,
      tertiary: AppColors.violetDark,
      tertiaryContainer: AppColors.scheduleVioletDark,
      onTertiaryContainer: AppColors.darkPrimaryInk,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkPrimaryInk,
      surfaceContainerLowest: AppColors.darkCanvas,
      surfaceContainerLow: AppColors.darkSurfaceSubtle,
      surfaceContainerHigh: AppColors.darkElevated,
      outlineVariant: AppColors.darkBorder,
      onSurfaceVariant: AppColors.darkMutedText,
      error: AppColors.errorDark,
      onError: AppColors.darkCanvas,
    );
    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final baseText = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;

    final primaryTextColor = AppColors.primaryText(isDark);
    final secondaryTextColor = AppColors.mutedText(isDark);
    final accentColor = AppColors.accent(isDark);
    final onAccentColor = AppColors.onAccent(isDark);

    final textTheme = baseText
        .apply(
          bodyColor: primaryTextColor,
          displayColor: primaryTextColor,
        )
        .copyWith(
          headlineMedium: baseText.headlineMedium?.copyWith(
            color: primaryTextColor,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            height: 1.18,
          ),
          headlineSmall: baseText.headlineSmall?.copyWith(
            color: primaryTextColor,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            height: 1.22,
          ),
          titleLarge: baseText.titleLarge?.copyWith(
            color: primaryTextColor,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            height: 1.25,
          ),
          titleMedium: baseText.titleMedium?.copyWith(
            color: primaryTextColor,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            height: 1.3,
          ),
          titleSmall: baseText.titleSmall?.copyWith(
            color: primaryTextColor,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
            height: 1.32,
          ),
          bodyLarge: baseText.bodyLarge?.copyWith(
            color: primaryTextColor,
            height: 1.48,
          ),
          bodyMedium: baseText.bodyMedium?.copyWith(
            color: primaryTextColor,
            height: 1.45,
          ),
          bodySmall: baseText.bodySmall?.copyWith(
            color: secondaryTextColor,
            height: 1.4,
          ),
          labelLarge: baseText.labelLarge?.copyWith(
            color: primaryTextColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.05,
            fontFeatures: tabularFeatures,
          ),
          labelSmall: baseText.labelSmall?.copyWith(
            color: secondaryTextColor,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
            fontFeatures: tabularFeatures,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.canvas(isDark),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 60,
        backgroundColor: AppColors.canvas(isDark),
        foregroundColor: primaryTextColor,
        surfaceTintColor: Colors.transparent,
        shape: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withAlpha(isDark ? 190 : 180),
            width: 1,
          ),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: primaryTextColor,
          fontWeight: FontWeight.w800,
          fontSize: 19,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: scheme.outlineVariant,
            width: 1,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 24,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: onAccentColor,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14.5,
            letterSpacing: 0.1,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          foregroundColor: accentColor,
          backgroundColor:
              isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurface,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          side: BorderSide(
            color: AppColors.border(isDark),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          foregroundColor: accentColor,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 3,
        highlightElevation: 6,
        backgroundColor: accentColor,
        foregroundColor: onAccentColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accentColor.withAlpha(isDark ? 38 : 26),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? accentColor : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? accentColor : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: AppColors.surface(isDark),
        indicatorColor: accentColor.withAlpha(isDark ? 42 : 26),
        minWidth: 84,
        selectedIconTheme: IconThemeData(color: accentColor, size: 22),
        unselectedIconTheme:
            IconThemeData(color: scheme.onSurfaceVariant, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: accentColor,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.compact,
          side: WidgetStatePropertyAll(
            BorderSide(color: scheme.outlineVariant),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor:
            isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurface,
        selectedColor: accentColor,
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
        secondaryLabelStyle: TextStyle(
          color: onAccentColor,
          fontWeight: FontWeight.w800,
          fontSize: 12.5,
        ),
        checkmarkColor: onAccentColor,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return onAccentColor;
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return accentColor;
          return scheme.surfaceContainerLow;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accentColor,
        inactiveTrackColor:
            isDark ? AppColors.canalDarkTrack : AppColors.canalLightTint,
        thumbColor: accentColor,
        overlayColor: accentColor.withAlpha(32),
        valueIndicatorColor: accentColor,
        valueIndicatorTextStyle: TextStyle(
          color: onAccentColor,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accentColor,
        linearTrackColor:
            isDark ? AppColors.canalDarkTrack : AppColors.canalLightTint,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? AppColors.darkElevated : AppColors.lightPrimaryInk,
        contentTextStyle: TextStyle(
          color: isDark ? AppColors.darkPrimaryInk : Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: isDark
              ? const BorderSide(color: AppColors.darkBorder)
              : BorderSide.none,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 1.5),
        ),
        labelStyle: TextStyle(
          color: secondaryTextColor,
          fontWeight: FontWeight.w500,
          fontSize: 13.5,
        ),
        floatingLabelStyle: TextStyle(
          color: accentColor,
          fontWeight: FontWeight.w700,
          fontSize: 13.5,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: 10,
      ),
    );
  }
}
