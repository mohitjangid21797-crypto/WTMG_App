import 'package:material_ui/material_ui.dart';

class AppColors {
  // Primary Dark Near-Black/Navy + Bright Cyan/Turquoise Palette
  static const Color darkCanvas = Color(0xFF0A0D14);
  static const Color darkSurface = Color(0xFF141924);
  static const Color darkSurfaceSubtle = Color(0xFF1B2231);
  static const Color darkElevated = Color(0xFF21293B);
  static const Color darkBorder = Color(0xFF263146);
  static const Color darkMutedText = Color(0xFF8B97AD);

  // Bright Cyan / Turquoise Accents
  static const Color cyanPrimary = Color(0xFF14C8F5);
  static const Color cyanDeep = Color(0xFF089ED4);
  static const Color cyanGlow = Color(0xFF4BE0FF);
  static const Color cyanSoft = Color(0xFF0F2D3D);
  static const Color cyanHalo = Color(0xFF10384B);

  // Restrained Category & Timeline Status Accents
  static const Color successGreen = Color(0xFF22C55E);
  static const Color violetAccent = Color(0xFFA855F7);
  static const Color warningAmber = Color(0xFFF59E0B);
  static const Color dangerRed = Color(0xFFEF4444);

  // Legacy & Semantic Aliases preserved for full compatibility across modules
  static const Color tealDeep = Color(0xFF0E2938);
  static const Color tealDarker = Color(0xFF071620);
  static const Color tealRingTint = Color(0xFF1D4458);
  static const Color tealTrack = Color(0xFF243347);

  static const Color amberAccent = cyanPrimary;
  static const Color amberDeep = cyanDeep;
  static const Color amberSoft = cyanSoft;
  static const Color amberHalo = cyanHalo;

  static const Color peachCard = Color(0xFFEAF7FC);
  static const Color peachRingTint = Color(0xFFCDEBF7);
  static const Color darkPeachCard = Color(0xFF192130);

  static const Color seedPrimary = cyanPrimary;
  static const Color azureGradientStart = Color(0xFF192436);
  static const Color azurePrimary = cyanPrimary;
  static const Color azureDeep = cyanDeep;
  static const Color azureSoftFill = cyanSoft;
  static const Color azureIconCircle = cyanPrimary;
  static const Color azureIconCircleEnd = cyanDeep;
  static const Color azureBorder = darkBorder;

  static const Color darkSheetStart = Color(0xFF161F2E);
  static const Color darkSheetEnd = Color(0xFF0E131D);

  static const Color secondaryTeal = Color(0xFF14B8A6);
  static const Color indigoAccent = violetAccent;
  static const Color restrictedAmber = warningAmber;

  // Light surfaces & ink (when user explicitly switches to Light mode in Settings)
  static const Color charcoalInk = Color(0xFF101828);
  static const Color slateLabel = Color(0xFF7D8A9F);
  static const Color lightCanvas = Color(0xFFF4F7FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFECF2F7);
  static const Color lightBorder = Color(0xFFDCE5EF);
  static const Color lightMutedText = Color(0xFF66748A);

  static LinearGradient azureHeroGradient({bool isDark = true}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF182233), Color(0xFF111724)]
            : const [Color(0xFF132D42), Color(0xFF0B1C2B)],
      );

  static LinearGradient azureSheetGradient({bool isDark = true}) =>
      azureHeroGradient(isDark: isDark);

  static const LinearGradient cyanButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2CD7FF), Color(0xFF0BB6EA)],
  );

  static const LinearGradient amberButtonGradient = cyanButtonGradient;
  static const LinearGradient iconCircleGradient = cyanButtonGradient;
}
