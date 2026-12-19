import 'package:material_ui/material_ui.dart';

/// WTMG Design System Color Tokens.
/// Light-first bright workspace palette with crisp white floating cards,
/// periwinkle-indigo primary accent, and pastel KPI gradients.
/// Includes a cohesive dark palette so Settings → Appearance → Dark stays refined.
class AppColors {
  // Light Theme Surfaces & Ink
  static const Color lightCanvas = Color(0xFFF4F5F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF7F8FC);
  static const Color lightBorder = Color(0xFFE6E9F2);
  static const Color lightPrimaryInk = Color(0xFF1C2038);
  static const Color lightMutedText = Color(0xFF7E859E);

  // Dark Theme Surfaces & Ink (Midnight Indigo Palette)
  static const Color darkCanvas = Color(0xFF101222);
  static const Color darkSurface = Color(0xFF181B2F);
  static const Color darkSurfaceSubtle = Color(0xFF1D213A);
  static const Color darkElevated = Color(0xFF222640);
  static const Color darkBorder = Color(0xFF2D3250);
  static const Color darkPrimaryInk = Color(0xFFEBEEFA);
  static const Color darkMutedText = Color(0xFF9BA2BF);

  // Primary Periwinkle-Indigo Brand Accents (compatibility token names kept)
  static const Color canalLight = Color(0xFF6E74F7);
  static const Color canalLightHover = Color(0xFF5B61E8);
  static const Color canalLightSoft = Color(0xFFEEF0FF);
  static const Color canalLightTint = Color(0xFFE1E4FF);
  static const Color canalLightBorder = Color(0xFFC5CAFC);

  static const Color canalDark = Color(0xFF8B91FF);
  static const Color canalDarkGlow = Color(0xFFA7ACFF);
  static const Color canalDarkSoft = Color(0xFF23274A);
  static const Color canalDarkTrack = Color(0xFF2A2E50);

  // Pastel KPI Gradient Tokens
  static const Color kpiIndigoStart = Color(0xFF969BFC);
  static const Color kpiIndigoEnd = Color(0xFF7C83FD);
  static const Color kpiTealStart = Color(0xFFA8D3DD);
  static const Color kpiTealEnd = Color(0xFF88BECA);
  static const Color kpiCoralStart = Color(0xFFF6BFB2);
  static const Color kpiCoralEnd = Color(0xFFED9D8E);
  static const Color kpiMintStart = Color(0xFF96E4B4);
  static const Color kpiMintEnd = Color(0xFF72D49A);

  // Chart & Timeline Accent Tokens
  static const Color chartCyan = Color(0xFF2BB5C8);
  static const Color chartAmber = Color(0xFFF5A623);
  static const Color chartCoral = Color(0xFFF29E91);
  static const Color chartMint = Color(0xFF6ED29A);
  static const Color chartIndigo = Color(0xFF7C83FD);

  // Semantic Status Tokens (Light / Dark)
  static const Color errorLight = Color(0xFFD95B52);
  static const Color errorDark = Color(0xFFF38B82);

  static const Color reviewLight = Color(0xFFD98B2B);
  static const Color reviewDark = Color(0xFFF0B45A);

  static const Color doneLight = Color(0xFF39A96B);
  static const Color doneDark = Color(0xFF72D49A);

  static const Color violetLight = Color(0xFF7C6CE0);
  static const Color violetDark = Color(0xFFA99CF2);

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
  static const Color scheduleAmberLight = Color(0xFFFFEFEA);
  static const Color scheduleAmberDark = Color(0xFF2D2229);
  static const Color scheduleCanalLight = Color(0xFFEAF6F9);
  static const Color scheduleCanalDark = Color(0xFF1A2936);
  static const Color scheduleGreenLight = Color(0xFFEAF8F0);
  static const Color scheduleGreenDark = Color(0xFF192C2B);
  static const Color scheduleVioletLight = Color(0xFFEEF0FF);
  static const Color scheduleVioletDark = Color(0xFF212442);

  // Compatibility Aliases (Cleanly mapped to Periwinkle-Indigo Tokens)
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

  static const Color cyanPrimary = chartCyan;
  static const Color cyanDeep = canalLight;
  static const Color cyanGlow = canalDarkGlow;
  static const Color cyanSoft = canalLightSoft;
  static const Color cyanHalo = canalLightTint;

  static const Color tealDeep = canalLight;
  static const Color tealDarker = Color(0xFF474CD6);
  static const Color tealRingTint = canalLightBorder;
  static const Color tealTrack = canalLightTint;

  static const Color amberAccent = chartAmber;
  static const Color amberDeep = reviewLight;
  static const Color amberSoft = scheduleAmberLight;
  static const Color amberHalo = Color(0xFFFAD8CC);

  static const Color peachCard = scheduleAmberLight;
  static const Color peachRingTint = Color(0xFFF2C2B5);
  static const Color darkPeachCard = scheduleAmberDark;

  static const Color seedPrimary = canalLight;
  static const Color secondaryTeal = chartCyan;
  static const Color indigoAccent = canalLight;
  static const Color restrictedAmber = reviewLight;

  static LinearGradient canalHeroGradient({bool isDark = false}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF2B3166), Color(0xFF1F234A)]
            : const [Color(0xFF8B91FC), Color(0xFF6E74F7)],
      );

  static LinearGradient azureHeroGradient({bool isDark = false}) =>
      canalHeroGradient(isDark: isDark);

  static LinearGradient azureSheetGradient({bool isDark = false}) =>
      canalHeroGradient(isDark: isDark);

  static const LinearGradient cyanButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [kpiIndigoStart, kpiIndigoEnd],
  );

  static const LinearGradient amberButtonGradient = cyanButtonGradient;
  static const LinearGradient iconCircleGradient = cyanButtonGradient;

  static const LinearGradient kpiIndigoGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [kpiIndigoStart, kpiIndigoEnd],
  );

  static const LinearGradient kpiTealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [kpiTealStart, kpiTealEnd],
  );

  static const LinearGradient kpiCoralGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [kpiCoralStart, kpiCoralEnd],
  );

  static const LinearGradient kpiMintGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [kpiMintStart, kpiMintEnd],
  );
}
