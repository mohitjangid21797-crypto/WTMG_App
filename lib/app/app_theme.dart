import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';

class AppTheme {
  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.cyanDeep,
      brightness: Brightness.light,
    );
    final scheme = baseScheme.copyWith(
      primary: AppColors.cyanDeep,
      onPrimary: Colors.white,
      primaryContainer: AppColors.peachCard,
      onPrimaryContainer: AppColors.tealDarker,
      secondary: AppColors.cyanPrimary,
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFDDF4FC),
      onSecondaryContainer: AppColors.tealDarker,
      tertiary: AppColors.violetAccent,
      surface: AppColors.lightSurface,
      onSurface: AppColors.charcoalInk,
      surfaceContainerLowest: AppColors.lightCanvas,
      surfaceContainerLow: AppColors.lightSurfaceSubtle,
      outlineVariant: AppColors.lightBorder,
      onSurfaceVariant: AppColors.lightMutedText,
      error: AppColors.dangerRed,
    );
    return _buildTheme(scheme, isDark: false);
  }

  static ThemeData dark() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.cyanPrimary,
      brightness: Brightness.dark,
    );
    final scheme = baseScheme.copyWith(
      primary: AppColors.cyanPrimary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.cyanSoft,
      onPrimaryContainer: Colors.white,
      secondary: AppColors.cyanGlow,
      onSecondary: AppColors.tealDarker,
      secondaryContainer: AppColors.darkElevated,
      onSecondaryContainer: Colors.white,
      tertiary: AppColors.violetAccent,
      tertiaryContainer: const Color(0xFF281D3D),
      surface: AppColors.darkSurface,
      onSurface: const Color(0xFFF3F6FB),
      surfaceContainerLowest: AppColors.darkCanvas,
      surfaceContainerLow: AppColors.darkSurfaceSubtle,
      surfaceContainerHigh: AppColors.darkElevated,
      outlineVariant: AppColors.darkBorder,
      onSurfaceVariant: AppColors.darkMutedText,
      error: AppColors.dangerRed,
    );
    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final baseText = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;

    final primaryTextColor =
        isDark ? const Color(0xFFF4F7FC) : AppColors.charcoalInk;
    final secondaryTextColor =
        isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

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
          ),
          labelSmall: baseText.labelSmall?.copyWith(
            color: secondaryTextColor,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.12,
          ),
        );

    final accentColor = isDark ? AppColors.cyanPrimary : AppColors.cyanDeep;

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? AppColors.darkCanvas : AppColors.lightCanvas,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 60,
        backgroundColor: isDark ? AppColors.darkCanvas : AppColors.lightCanvas,
        foregroundColor: primaryTextColor,
        surfaceTintColor: Colors.transparent,
        shape: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withAlpha(isDark ? 160 : 140),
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
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: scheme.outlineVariant.withAlpha(isDark ? 200 : 150),
            width: 1,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withAlpha(150),
        thickness: 1,
        space: 24,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          foregroundColor: isDark ? AppColors.cyanGlow : AppColors.cyanDeep,
          backgroundColor: isDark ? AppColors.darkSurfaceSubtle : Colors.white,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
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
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        highlightElevation: 6,
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: accentColor.withAlpha(32),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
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
        backgroundColor: isDark ? AppColors.darkSurface : scheme.surface,
        indicatorColor: accentColor.withAlpha(34),
        minWidth: 80,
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
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: BorderSide(color: scheme.outlineVariant),
        backgroundColor: isDark ? AppColors.darkSurfaceSubtle : Colors.white,
        selectedColor: accentColor,
        labelStyle: TextStyle(
          color: scheme.onSurface,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
        secondaryLabelStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        ),
        checkmarkColor: Colors.white,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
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
            isDark ? AppColors.darkElevated : AppColors.peachCard,
        thumbColor: accentColor,
        overlayColor: accentColor.withAlpha(36),
        valueIndicatorColor: accentColor,
        valueIndicatorTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: accentColor,
        linearTrackColor:
            isDark ? AppColors.darkElevated : AppColors.peachCard,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? AppColors.darkElevated : AppColors.charcoalInk,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: AppColors.cyanPrimary.withAlpha(90),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1.1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1.1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: accentColor, width: 1.6),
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
