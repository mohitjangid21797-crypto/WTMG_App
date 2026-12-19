import 'package:material_ui/material_ui.dart';

/// WTMG Canal & River Design System Color Tokens.
/// Supports a dark-first visual experience with crisp canal-cyan highlights
/// and a balanced mist-tinted light theme.
class AppColors {
  // Light Theme Surfaces & Ink
  static const Color lightCanvas = Color(0xFFF2F5F4);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFE7EEEC);
  static const Color lightBorder = Color(0xFFD6DEDC);
  static const Color lightPrimaryInk = Color(0xFF122B33);
  static const Color lightMutedText = Color(0xFF58707A);

  // Dark Theme Surfaces & Ink (Deep Navy / Blue-Green Canal Palette)
  static const Color darkCanvas = Color(0xFF0C1A1F);
  static const Color darkSurface = Color(0xFF12242A);
  static const Color darkSurfaceSubtle = Color(0xFF152B33);
  static const Color darkElevated = Color(0xFF1A343D);
  static const Color darkBorder = Color(0xFF27393F);
  static const Color darkPrimaryInk = Color(0xFFE2ECEE);
  static const Color darkMutedText = Color(0xFF93A9B0);

  // Canal Brand Accents
  static const Color canalLight = Color(0xFF0A6670);
  static const Color canalLightHover = Color(0xFF08525B);
  static const Color canalLightSoft = Color(0xFFE2F1F2);
  static const Color canalLightTint = Color(0xFFC5E3E6);
  static const Color canalLightBorder = Color(0xFF83C2C8);

  static const Color canalDark = Color(0xFF5BB4BC);
  static const Color canalDarkGlow = Color(0xFF7AD2DA);
  static const Color canalDarkSoft = Color(0xFF14313A);
  static const Color canalDarkTrack = Color(0xFF213A42);

  // Semantic Status Tokens (Light / Dark)
  static const Color errorLight = Color(0xFFC43B2B);
  static const Color errorDark = Color(0xFFEF7A68);

  static const Color reviewLight = Color(0xFFA8730A);
  static const Color reviewDark = Color(0xFFE4B54D);

  static const Color doneLight = Color(0xFF3F7D4F);
  static const Color doneDark = Color(0xFF79BF8B);

  static const Color violetLight = Color(0xFF6A4C9C);
  static const Color violetDark = Color(0xFFA992E2);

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
  static const Color scheduleAmberLight = Color(0xFFFAF3DC);
  static const Color scheduleAmberDark = Color(0xFF202A24);
  static const Color scheduleCanalLight = Color(0xFFE3F2F3);
  static const Color scheduleCanalDark = Color(0xFF163038);
  static const Color scheduleGreenLight = Color(0xFFE5F3E8);
  static const Color scheduleGreenDark = Color(0xFF162C26);
  static const Color scheduleVioletLight = Color(0xFFEDEAF6);
  static const Color scheduleVioletDark = Color(0xFF1D2936);

  // Compatibility Aliases (Cleanly mapped to WTMG Canal Tokens)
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

  static const Color cyanPrimary = canalDark;
  static const Color cyanDeep = canalLight;
  static const Color cyanGlow = canalDarkGlow;
  static const Color cyanSoft = canalLightSoft;
  static const Color cyanHalo = canalLightTint;

  static const Color tealDeep = canalLight;
  static const Color tealDarker = Color(0xFF063E44);
  static const Color tealRingTint = canalLightBorder;
  static const Color tealTrack = canalLightTint;

  static const Color amberAccent = canalDark;
  static const Color amberDeep = canalLight;
  static const Color amberSoft = canalLightSoft;
  static const Color amberHalo = canalLightTint;

  static const Color peachCard = canalLightSoft;
  static const Color peachRingTint = canalLightBorder;
  static const Color darkPeachCard = canalDarkSoft;

  static const Color seedPrimary = canalLight;
  static const Color secondaryTeal = canalLight;
  static const Color indigoAccent = violetLight;
  static const Color restrictedAmber = reviewLight;

  static LinearGradient canalHeroGradient({bool isDark = true}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF15343D), Color(0xFF0F2329)]
            : const [Color(0xFF0B727D), Color(0xFF074F57)],
      );

  static LinearGradient azureHeroGradient({bool isDark = true}) =>
      canalHeroGradient(isDark: isDark);

  static LinearGradient azureSheetGradient({bool isDark = true}) =>
      canalHeroGradient(isDark: isDark);

  static const LinearGradient cyanButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [canalDark, Color(0xFF3E97A0)],
  );

  static const LinearGradient amberButtonGradient = cyanButtonGradient;
  static const LinearGradient iconCircleGradient = cyanButtonGradient;
}
