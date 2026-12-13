import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';

class AppTheme {
  static ThemeData light() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.azurePrimary,
      brightness: Brightness.light,
    );
    final scheme = baseScheme.copyWith(
      primary: AppColors.azurePrimary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.azureSoftFill,
      onPrimaryContainer: AppColors.azureDeep,
      secondary: AppColors.secondaryTeal,
      tertiary: AppColors.indigoAccent,
      surface: AppColors.lightSurface,
      onSurface: AppColors.charcoalInk,
      surfaceContainerLowest: AppColors.lightCanvas,
      surfaceContainerLow: AppColors.lightSurfaceSubtle,
      outlineVariant: AppColors.lightBorder,
      onSurfaceVariant: AppColors.lightMutedText,
    );
    return _buildTheme(scheme, isDark: false);
  }

  static ThemeData dark() {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: AppColors.azurePrimary,
      brightness: Brightness.dark,
    );
    final scheme = baseScheme.copyWith(
      primary: AppColors.azurePrimary,
      onPrimary: Colors.white,
      primaryContainer: AppColors.darkSheetStart,
      onPrimaryContainer: Colors.white,
      secondary: AppColors.secondaryTeal,
      tertiary: const Color(0xFF8C9EFF),
      surface: AppColors.darkSurface,
      surfaceContainerLowest: AppColors.darkCanvas,
      surfaceContainerLow: AppColors.darkSurfaceSubtle,
      outlineVariant: AppColors.darkBorder,
      onSurfaceVariant: AppColors.darkMutedText,
    );
    return _buildTheme(scheme, isDark: true);
  }

  static ThemeData _buildTheme(ColorScheme scheme, {required bool isDark}) {
    final baseText = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;

    final textTheme = baseText.copyWith(
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.2,
      ),
      headlineSmall: baseText.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.35,
        height: 1.24,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.25,
        height: 1.28,
      ),
      titleMedium: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        height: 1.32,
      ),
      titleSmall: baseText.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.05,
        height: 1.34,
      ),
      bodyLarge: baseText.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: baseText.bodyMedium?.copyWith(height: 1.48),
      bodySmall: baseText.bodySmall?.copyWith(height: 1.42),
      labelLarge: baseText.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.05,
      ),
      labelSmall: baseText.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          isDark ? AppColors.darkCanvas : AppColors.lightCanvas,
      textTheme: textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        toolbarHeight: 60,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        shape: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withAlpha(150),
            width: 1,
          ),
        ),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w800,
          fontSize: 20,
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
            color: scheme.outlineVariant.withAlpha(isDark ? 200 : 165),
            width: 1,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withAlpha(170),
        thickness: 1,
        space: 24,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.azurePrimary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
          elevation: 1.5,
          shadowColor: AppColors.azurePrimary.withAlpha(90),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          foregroundColor: AppColors.azurePrimary,
          backgroundColor: isDark
              ? AppColors.darkSurfaceSubtle.withAlpha(120)
              : AppColors.azureSoftFill.withAlpha(110),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          side: BorderSide(
            color: isDark ? scheme.outlineVariant : AppColors.azureBorder,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          foregroundColor: AppColors.azurePrimary,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 3,
        highlightElevation: 6,
        backgroundColor: AppColors.azurePrimary,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor:
            isDark ? AppColors.azurePrimary.withAlpha(46) : AppColors.azureSoftFill,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.azurePrimary : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? AppColors.azurePrimary : scheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: scheme.surface,
        indicatorColor:
            isDark ? AppColors.azurePrimary.withAlpha(46) : AppColors.azureSoftFill,
        minWidth: 80,
        selectedIconTheme:
            const IconThemeData(color: AppColors.azurePrimary, size: 22),
        unselectedIconTheme:
            IconThemeData(color: scheme.onSurfaceVariant, size: 22),
        selectedLabelTextStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.azurePrimary,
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
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        side: BorderSide(
          color: isDark ? scheme.outlineVariant : AppColors.azureBorder,
        ),
        backgroundColor:
            isDark ? AppColors.darkSurfaceSubtle : AppColors.lightCanvas,
        selectedColor: AppColors.azurePrimary,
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
          if (states.contains(WidgetState.selected)) {
            return AppColors.azurePrimary;
          }
          return scheme.surfaceContainerLow;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: AppColors.azurePrimary,
        inactiveTrackColor:
            isDark ? AppColors.darkSurfaceSubtle : AppColors.azureSoftFill,
        thumbColor: AppColors.azurePrimary,
        overlayColor: AppColors.azurePrimary.withAlpha(32),
        valueIndicatorColor: AppColors.charcoalInk,
        valueIndicatorTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.azurePrimary,
        linearTrackColor:
            isDark ? AppColors.darkSurfaceSubtle : AppColors.azureSoftFill,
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
        backgroundColor: AppColors.charcoalInk,
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1.2),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1.2),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.azurePrimary, width: 1.8),
        ),
        labelStyle: TextStyle(
          color: isDark ? AppColors.darkMutedText : AppColors.slateLabel,
          fontWeight: FontWeight.w500,
          fontSize: 13,
        ),
        floatingLabelStyle: const TextStyle(
          color: AppColors.azurePrimary,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 2,
          vertical: 12,
        ),
      ),
      listTileTheme: const ListTileThemeData(
        minVerticalPadding: 10,
      ),
    );
  }
}
