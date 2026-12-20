import 'package:material_ui/material_ui.dart';

/// WTMG Design System Color Tokens.
/// Light-first bright workspace palette inspired by crisp electric blue,
/// emerald mint green, warm golden amber, and pure white floating cards
/// on an airy cool-grey canvas.
class AppColors {
  // Light Theme Surfaces & Ink
  static const Color lightCanvas = Color(0xFFF3F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF5F8FC);
  static const Color lightBorder = Color(0xFFE6ECF4);
  static const Color lightPrimaryInk = Color(0xFF141922);
  static const Color lightMutedText = Color(0xFF748091);

  // Dark Theme Surfaces & Ink (Refined Midnight Slate Palette)
  static const Color darkCanvas = Color(0xFF0D1117);
  static const Color darkSurface = Color(0xFF151B24);
  static const Color darkSurfaceSubtle = Color(0xFF1B2330);
  static const Color darkElevated = Color(0xFF212B3B);
  static const Color darkBorder = Color(0xFF2B3648);
  static const Color darkPrimaryInk = Color(0xFFEEF2F7);
  static const Color darkMutedText = Color(0xFF8E9CAE);

  // Primary Electric Blue Brand Accents (compatibility token names preserved)
  static const Color canalLight = Color(0xFF0B74E5);
  static const Color canalLightHover = Color(0xFF095EC0);
  static const Color canalLightSoft = Color(0xFFE9F3FE);
  static const Color canalLightTint = Color(0xFFD6E9FC);
  static const Color canalLightBorder = Color(0xFFB3D5FA);

  static const Color canalDark = Color(0xFF3B93F5);
  static const Color canalDarkGlow = Color(0xFF66ACFA);
  static const Color canalDarkSoft = Color(0xFF132740);
  static const Color canalDarkTrack = Color(0xFF22344C);

  // Reference Dashboard Signature Accents
  static const Color electricBlue = Color(0xFF0B74E5);
  static const Color electricBlueLight = Color(0xFF228DF7);
  static const Color electricBlueDark = Color(0xFF085BC0);
  static const Color emeraldGreen = Color(0xFF12C98E);
  static const Color emeraldGreenLight = Color(0xFF27DCA1);
  static const Color warmAmber = Color(0xFFF4BE22);
  static const Color warmAmberLight = Color(0xFFFFD147);
  static const Color obsidianInk = Color(0xFF141922);

  // Gradient / KPI compatibility tokens (mapped to Electric Blue / Emerald / Amber)
  static const Color kpiIndigoStart = electricBlueLight;
  static const Color kpiIndigoEnd = electricBlue;
  static const Color kpiTealStart = Color(0xFF2ED9A0);
  static const Color kpiTealEnd = emeraldGreen;
  static const Color kpiCoralStart = Color(0xFFFFD147);
  static const Color kpiCoralEnd = warmAmber;
  static const Color kpiMintStart = Color(0xFF36DCAA);
  static const Color kpiMintEnd = Color(0xFF0FB882);

  // Chart & Timeline Accent Tokens
  static const Color chartCyan = electricBlue;
  static const Color chartAmber = warmAmber;
  static const Color chartCoral = Color(0xFFE85D5A);
  static const Color chartMint = emeraldGreen;
  static const Color chartIndigo = electricBlue;

  // Semantic Status Tokens (Light / Dark)
  static const Color errorLight = Color(0xFFDC4C49);
  static const Color errorDark = Color(0xFFF27D7A);

  static const Color reviewLight = warmAmber;
  static const Color reviewDark = Color(0xFFF6CB4E);

  static const Color doneLight = emeraldGreen;
  static const Color doneDark = Color(0xFF2DD8A0);

  static const Color violetLight = Color(0xFF4F6DF5);
  static const Color violetDark = Color(0xFF839AF9);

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
  static const Color scheduleAmberLight = Color(0xFFFFF8E1);
  static const Color scheduleAmberDark = Color(0xFF2C2618);
  static const Color scheduleCanalLight = Color(0xFFE9F3FE);
  static const Color scheduleCanalDark = Color(0xFF14263C);
  static const Color scheduleGreenLight = Color(0xFFE6FAF3);
  static const Color scheduleGreenDark = Color(0xFF132C25);
  static const Color scheduleVioletLight = Color(0xFFEEF1FE);
  static const Color scheduleVioletDark = Color(0xFF1D243C);

  // Compatibility Aliases (Mapped cleanly to Electric Blue / Emerald / Amber)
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
  static const Color amberDeep = Color(0xFFC99708);
  static const Color amberSoft = scheduleAmberLight;
  static const Color amberHalo = Color(0xFFFDE9A6);

  static const Color peachCard = scheduleAmberLight;
  static const Color peachRingTint = Color(0xFFF7D774);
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
            ? const [Color(0xFF1A4B8A), Color(0xFF0E2B54)]
            : const [electricBlueLight, electricBlue],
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
    colors: [emeraldGreenLight, Color(0xFF0EB37E)],
  );
}
