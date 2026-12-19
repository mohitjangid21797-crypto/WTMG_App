import 'package:material_ui/material_ui.dart';

/// WTMG Minimal Navy, Emerald & Off-White Design System Color Tokens.
/// Matches the crisp light card aesthetic with deep midnight-navy active pills,
/// solid ink-black summary banners, emerald progress indicators, and coral
/// priority/alert accents, while preserving a balanced dark theme option.
class AppColors {
  // Light Theme Surfaces & Ink (Default)
  static const Color lightCanvas = Color(0xFFF6F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF0F2F6);
  static const Color lightBorder = Color(0xFFE7EAF0);
  static const Color lightPrimaryInk = Color(0xFF0E1220);
  static const Color lightMutedText = Color(0xFF777E90);

  // Dark Theme Surfaces & Ink (Optional Appearance Toggle)
  static const Color darkCanvas = Color(0xFF0B0E17);
  static const Color darkSurface = Color(0xFF131726);
  static const Color darkSurfaceSubtle = Color(0xFF1A2033);
  static const Color darkElevated = Color(0xFF212842);
  static const Color darkBorder = Color(0xFF2A324D);
  static const Color darkPrimaryInk = Color(0xFFF2F4FA);
  static const Color darkMutedText = Color(0xFF9AA2B8);

  // Core Brand Accents (Midnight Navy + Ink Banner + Emerald Progress + Coral Dot)
  static const Color navyPrimary = Color(0xFF131A4B);
  static const Color navyPrimaryHover = Color(0xFF0D1236);
  static const Color navySoft = Color(0xFFEEF0FA);
  static const Color navyDarkAccent = Color(0xFF7C8EFF);
  static const Color inkBanner = Color(0xFF0B0D12);
  static const Color infoBubble = Color(0xFF3B82F6);

  // Emerald Progress & Checkmark Tokens
  static const Color emeraldProgress = Color(0xFF16B383);
  static const Color emeraldSoft = Color(0xFFE6F8F2);
  static const Color emeraldDark = Color(0xFF34D399);

  // Semantic Status Tokens (Light / Dark)
  static const Color errorLight = Color(0xFFE5484D);
  static const Color errorDark = Color(0xFFF87171);
  static const Color errorSoft = Color(0xFFFFF0F0);

  static const Color reviewLight = Color(0xFFD9820B);
  static const Color reviewDark = Color(0xFFFBBF24);
  static const Color reviewSoft = Color(0xFFFFF7E6);

  static const Color doneLight = emeraldProgress;
  static const Color doneDark = emeraldDark;

  static const Color violetLight = Color(0xFF5A52C7);
  static const Color violetDark = Color(0xFFA5B4FC);

  // Canal compatibility tokens mapped cleanly to the new palette
  static const Color canalLight = navyPrimary;
  static const Color canalLightHover = navyPrimaryHover;
  static const Color canalLightSoft = navySoft;
  static const Color canalLightTint = Color(0xFFE8EBF2);
  static const Color canalLightBorder = Color(0xFFCFD6E6);

  static const Color canalDark = navyDarkAccent;
  static const Color canalDarkGlow = Color(0xFFA5B4FC);
  static const Color canalDarkSoft = Color(0xFF1E2540);
  static const Color canalDarkTrack = Color(0xFF28304A);

  // Adaptive Resolvers
  static Color accent(bool isDark) => isDark ? navyDarkAccent : navyPrimary;
  static Color onAccent(bool isDark) => isDark ? darkCanvas : Colors.white;
  static Color progress(bool isDark) => isDark ? emeraldDark : emeraldProgress;
  static Color progressTrack(bool isDark) =>
      isDark ? const Color(0xFF28304A) : const Color(0xFFE8EBF2);
  static Color banner(bool isDark) =>
      isDark ? const Color(0xFF040508) : inkBanner;
  static Color canvas(bool isDark) => isDark ? darkCanvas : lightCanvas;
  static Color surface(bool isDark) => isDark ? darkSurface : lightSurface;
  static Color subtleSurface(bool isDark) =>
      isDark ? darkSurfaceSubtle : lightSurfaceSubtle;
  static Color elevatedSurface(bool isDark) =>
      isDark ? darkElevated : navySoft;
  static Color border(bool isDark) => isDark ? darkBorder : lightBorder;
  static Color primaryText(bool isDark) =>
      isDark ? darkPrimaryInk : lightPrimaryInk;
  static Color mutedText(bool isDark) =>
      isDark ? darkMutedText : lightMutedText;

  static Color danger(bool isDark) => isDark ? errorDark : errorLight;
  static Color warning(bool isDark) => isDark ? reviewDark : reviewLight;
  static Color success(bool isDark) => isDark ? doneDark : doneLight;
  static Color violet(bool isDark) => isDark ? violetDark : violetLight;

  // Timeline / Schedule Surfaces (Crisp White Cards on Light Canvas)
  static const Color scheduleAmberLight = Color(0xFFFFFCF3);
  static const Color scheduleAmberDark = Color(0xFF1B2030);
  static const Color scheduleCanalLight = Color(0xFFFFFFFF);
  static const Color scheduleCanalDark = Color(0xFF181D2E);
  static const Color scheduleGreenLight = Color(0xFFF3FBF8);
  static const Color scheduleGreenDark = Color(0xFF142423);
  static const Color scheduleVioletLight = Color(0xFFF6F7FC);
  static const Color scheduleVioletDark = Color(0xFF1D2236);

  // Compatibility Aliases
  static const Color charcoalInk = lightPrimaryInk;
  static const Color slateLabel = lightMutedText;

  static const Color royalBlue = navyPrimary;
  static const Color royalBlueBright = navyDarkAccent;
  static const Color royalBlueDark = navyPrimaryHover;
  static const Color iceBlueSoft = navySoft;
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

  static const Color successGreen = emeraldProgress;
  static const Color violetAccent = violetLight;
  static const Color warningAmber = reviewLight;
  static const Color dangerRed = errorLight;

  static const Color cyanPrimary = emeraldProgress;
  static const Color cyanDeep = navyPrimary;
  static const Color cyanGlow = emeraldDark;
  static const Color cyanSoft = emeraldSoft;
  static const Color cyanHalo = canalLightTint;

  static const Color tealDeep = navyPrimary;
  static const Color tealDarker = navyPrimaryHover;
  static const Color tealRingTint = canalLightBorder;
  static const Color tealTrack = canalLightTint;

  static const Color amberAccent = reviewLight;
  static const Color amberDeep = reviewLight;
  static const Color amberSoft = reviewSoft;
  static const Color amberHalo = canalLightTint;

  static const Color peachCard = lightSurfaceSubtle;
  static const Color peachRingTint = lightBorder;
  static const Color darkPeachCard = darkSurfaceSubtle;

  static const Color seedPrimary = navyPrimary;
  static const Color secondaryTeal = emeraldProgress;
  static const Color indigoAccent = violetLight;
  static const Color restrictedAmber = reviewLight;

  static LinearGradient canalHeroGradient({bool isDark = false}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF1A2248), Color(0xFF0E1228)]
            : const [Color(0xFF131A4B), Color(0xFF0B0E22)],
      );

  static LinearGradient azureHeroGradient({bool isDark = false}) =>
      canalHeroGradient(isDark: isDark);

  static LinearGradient azureSheetGradient({bool isDark = false}) =>
      canalHeroGradient(isDark: isDark);

  static const LinearGradient cyanButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navyPrimary, Color(0xFF212B72)],
  );

  static const LinearGradient amberButtonGradient = cyanButtonGradient;
  static const LinearGradient iconCircleGradient = cyanButtonGradient;
}
