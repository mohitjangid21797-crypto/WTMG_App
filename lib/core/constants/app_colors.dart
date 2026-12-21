import 'package:material_ui/material_ui.dart';

/// WTMG Design System Color Tokens.
/// Calm, high-contrast SaaS research workspace palette built on crisp slate
/// neutrals, authoritative cobalt accents, accessible forest/amber/crimson
/// semantic inks, and clean hairline borders.
class AppColors {
  // Light Theme Surfaces & Ink
  static const Color lightCanvas = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF1F4F8);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightPrimaryInk = Color(0xFF0F172A);
  static const Color lightMutedText = Color(0xFF526071);

  // Dark Theme Surfaces & Ink (Refined Obsidian Slate Palette)
  static const Color darkCanvas = Color(0xFF0B0F17);
  static const Color darkSurface = Color(0xFF121826);
  static const Color darkSurfaceSubtle = Color(0xFF182032);
  static const Color darkElevated = Color(0xFF1F2A3E);
  static const Color darkBorder = Color(0xFF283449);
  static const Color darkPrimaryInk = Color(0xFFF1F5F9);
  static const Color darkMutedText = Color(0xFF94A3B8);

  // Primary Cobalt Brand Accents (compatibility token names preserved)
  static const Color canalLight = Color(0xFF1D4ED8);
  static const Color canalLightHover = Color(0xFF1E40AF);
  static const Color canalLightSoft = Color(0xFFEFF6FF);
  static const Color canalLightTint = Color(0xFFDBEAFE);
  static const Color canalLightBorder = Color(0xFFBFDBFE);

  static const Color canalDark = Color(0xFF60A5FA);
  static const Color canalDarkGlow = Color(0xFF93C5FD);
  static const Color canalDarkSoft = Color(0xFF172554);
  static const Color canalDarkTrack = Color(0xFF1E3A5F);

  // Signature Dashboard Accents
  static const Color electricBlue = Color(0xFF1D4ED8);
  static const Color electricBlueLight = Color(0xFF2563EB);
  static const Color electricBlueDark = Color(0xFF1E40AF);
  static const Color emeraldGreen = Color(0xFF15803D);
  static const Color emeraldGreenLight = Color(0xFF16A34A);
  static const Color warmAmber = Color(0xFFB45309);
  static const Color warmAmberLight = Color(0xFFD97706);
  static const Color obsidianInk = Color(0xFF0F172A);

  // Gradient / KPI compatibility tokens
  static const Color kpiIndigoStart = electricBlueLight;
  static const Color kpiIndigoEnd = electricBlue;
  static const Color kpiTealStart = Color(0xFF16A34A);
  static const Color kpiTealEnd = emeraldGreen;
  static const Color kpiCoralStart = Color(0xFFD97706);
  static const Color kpiCoralEnd = warmAmber;
  static const Color kpiMintStart = Color(0xFF0D9488);
  static const Color kpiMintEnd = Color(0xFF0F766E);

  // Chart & Timeline Accent Tokens
  static const Color chartCyan = electricBlue;
  static const Color chartAmber = warmAmberLight;
  static const Color chartCoral = Color(0xFFDC2626);
  static const Color chartMint = emeraldGreenLight;
  static const Color chartIndigo = Color(0xFF4338CA);

  // Semantic Status Tokens (Light / Dark, WCAG AA calibrated)
  static const Color errorLight = Color(0xFFB91C1C);
  static const Color errorDark = Color(0xFFF87171);

  static const Color reviewLight = Color(0xFFB45309);
  static const Color reviewDark = Color(0xFFFBBF24);

  static const Color doneLight = Color(0xFF15803D);
  static const Color doneDark = Color(0xFF34D399);

  static const Color violetLight = Color(0xFF4F46E5);
  static const Color violetDark = Color(0xFFA5B4FC);

  // Adaptive Resolvers
  static Color accent(bool isDark) => isDark ? canalDark : canalLight;
  static Color onAccent(bool isDark) => isDark ? darkCanvas : Colors.white;
  static Color canvas(bool isDark) => isDark ? darkCanvas : lightCanvas;
  static Color surface(bool isDark) => isDark ? darkSurface : lightSurface;
  static Color subtleSurface(bool isDark) =>
      isDark ? darkSurfaceSubtle : lightSurfaceSubtle;
  static Color elevatedSurface(bool isDark) =>
      isDark ? darkElevated : canalLightSoft;
  static Color border(bool isDark) => isDark ? darkBorder : lightBorder;
  static Color primaryText(bool isDark) =>
      isDark ? darkPrimaryInk : lightPrimaryInk;
  static Color mutedText(bool isDark) =>
      isDark ? darkMutedText : lightMutedText;

  static Color danger(bool isDark) => isDark ? errorDark : errorLight;
  static Color warning(bool isDark) => isDark ? reviewDark : reviewLight;
  static Color success(bool isDark) => isDark ? doneDark : doneLight;
  static Color violet(bool isDark) => isDark ? violetDark : violetLight;

  // Timeline / Schedule Tinted Surfaces
  static const Color scheduleAmberLight = Color(0xFFFFFBEB);
  static const Color scheduleAmberDark = Color(0xFF2B2214);
  static const Color scheduleCanalLight = Color(0xFFEFF6FF);
  static const Color scheduleCanalDark = Color(0xFF15243B);
  static const Color scheduleGreenLight = Color(0xFFF0FDF4);
  static const Color scheduleGreenDark = Color(0xFF12281D);
  static const Color scheduleVioletLight = Color(0xFFEEF2FF);
  static const Color scheduleVioletDark = Color(0xFF1E223B);

  // Compatibility Aliases
  static const Color charcoalInk = lightPrimaryInk;
  static const Color slateLabel = lightMutedText;

  static const Color royalBlue = canalLight;
  static const Color royalBlueBright = canalDark;
  static const Color royalBlueDark = canalLightHover;
  static const Color iceBlueSoft = canalLightSoft;
  static const Color iceBlueTint = canalLightTint;
  static const Color iceBlueBorder = canalLightBorder;

  static const Color pastelYellow = scheduleAmberLight;
  static const Color pastelYellowDark = scheduleAmberDark;
  static const Color pastelMint = scheduleCanalLight;
  static const Color pastelMintDark = scheduleCanalDark;
  static const Color pastelGreen = scheduleGreenLight;
  static const Color pastelGreenDark = scheduleGreenDark;
  static const Color pastelBlue = scheduleVioletLight;
  static const Color pastelBlueDark = scheduleVioletDark;

  static const Color successGreen = doneLight;
  static const Color violetAccent = violetLight;
  static const Color warningAmber = reviewLight;
  static const Color dangerRed = errorLight;

  static const Color cyanPrimary = electricBlue;
  static const Color cyanDeep = electricBlueDark;
  static const Color cyanGlow = canalDarkGlow;
  static const Color cyanSoft = canalLightSoft;
  static const Color cyanHalo = canalLightTint;

  static const Color tealDeep = electricBlue;
  static const Color tealDarker = electricBlueDark;
  static const Color tealRingTint = canalLightBorder;
  static const Color tealTrack = canalLightTint;

  static const Color amberAccent = warmAmber;
  static const Color amberDeep = Color(0xFF92400E);
  static const Color amberSoft = scheduleAmberLight;
  static const Color amberHalo = Color(0xFFFEF3C7);

  static const Color peachCard = scheduleAmberLight;
  static const Color peachRingTint = Color(0xFFFCD34D);
  static const Color darkPeachCard = scheduleAmberDark;

  static const Color seedPrimary = electricBlue;
  static const Color secondaryTeal = emeraldGreen;
  static const Color indigoAccent = electricBlue;
  static const Color restrictedAmber = warmAmber;

  static LinearGradient canalHeroGradient({bool isDark = false}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF1E3A5F), Color(0xFF11223D)]
            : const [Color(0xFF1E40AF), Color(0xFF1D4ED8)],
      );

  static LinearGradient azureHeroGradient({bool isDark = false}) =>
      canalHeroGradient(isDark: isDark);

  static LinearGradient azureSheetGradient({bool isDark = false}) =>
      canalHeroGradient(isDark: isDark);

  static const LinearGradient cyanButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlueLight, electricBlue],
  );

  static const LinearGradient amberButtonGradient = cyanButtonGradient;
  static const LinearGradient iconCircleGradient = cyanButtonGradient;

  static const LinearGradient kpiIndigoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [electricBlueLight, electricBlue],
  );

  static const LinearGradient kpiTealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [emeraldGreenLight, emeraldGreen],
  );

  static const LinearGradient kpiCoralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [warmAmberLight, warmAmber],
  );

  static const LinearGradient kpiMintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [kpiMintStart, kpiMintEnd],
  );
}
