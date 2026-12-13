import 'package:material_ui/material_ui.dart';

class AppColors {
  // Crisp Light Surfaces + Clean Slate Ink (Primary Light UI Kit Palette)
  static const Color lightCanvas = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF1F5F9);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color charcoalInk = Color(0xFF0F172A);
  static const Color lightMutedText = Color(0xFF64748B);
  static const Color slateLabel = Color(0xFF64748B);

  // Clean Dark Surfaces (when user switches to Dark Mode in Settings)
  static const Color darkCanvas = Color(0xFF0B1120);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkSurfaceSubtle = Color(0xFF1E293B);
  static const Color darkElevated = Color(0xFF263348);
  static const Color darkBorder = Color(0xFF283548);
  static const Color darkMutedText = Color(0xFF94A3B8);

  // Royal / Cobalt Blue Brand Accents
  static const Color royalBlue = Color(0xFF2563EB);
  static const Color royalBlueBright = Color(0xFF3B82F6);
  static const Color royalBlueDark = Color(0xFF1D4ED8);
  static const Color iceBlueSoft = Color(0xFFEFF6FF);
  static const Color iceBlueTint = Color(0xFFDBEAFE);
  static const Color iceBlueBorder = Color(0xFF93C5FD);

  // Soft Pastel Schedule Card Surfaces (Schedule / Calendar Timeline)
  static const Color pastelYellow = Color(0xFFFEF9C3);
  static const Color pastelYellowDark = Color(0xFF292514);
  static const Color pastelMint = Color(0xFFCCFBF1);
  static const Color pastelMintDark = Color(0xFF122B28);
  static const Color pastelGreen = Color(0xFFDCFCE7);
  static const Color pastelGreenDark = Color(0xFF13291C);
  static const Color pastelBlue = Color(0xFFDBEAFE);
  static const Color pastelBlueDark = Color(0xFF172542);

  // Semantic Status Colors
  static const Color successGreen = Color(0xFF16A34A);
  static const Color violetAccent = Color(0xFF7C3AED);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color dangerRed = Color(0xFFDC2626);

  // Semantic & Compatibility Aliases mapped cleanly to the Royal Blue UI Kit
  static const Color cyanPrimary = royalBlueBright;
  static const Color cyanDeep = royalBlue;
  static const Color cyanGlow = Color(0xFF60A5FA);
  static const Color cyanSoft = iceBlueSoft;
  static const Color cyanHalo = iceBlueTint;

  static const Color tealDeep = royalBlueDark;
  static const Color tealDarker = Color(0xFF1E3A8A);
  static const Color tealRingTint = iceBlueBorder;
  static const Color tealTrack = Color(0xFFDBEAFE);

  static const Color amberAccent = royalBlue;
  static const Color amberDeep = royalBlueDark;
  static const Color amberSoft = iceBlueSoft;
  static const Color amberHalo = iceBlueTint;

  static const Color peachCard = iceBlueSoft;
  static const Color peachRingTint = iceBlueBorder;
  static const Color darkPeachCard = Color(0xFF162136);

  static const Color seedPrimary = royalBlue;
  static const Color azureGradientStart = royalBlue;
  static const Color azurePrimary = royalBlue;
  static const Color azureDeep = royalBlueDark;
  static const Color azureSoftFill = iceBlueSoft;
  static const Color azureIconCircle = royalBlue;
  static const Color azureIconCircleEnd = royalBlueDark;
  static const Color azureBorder = lightBorder;

  static const Color darkSheetStart = Color(0xFF172554);
  static const Color darkSheetEnd = Color(0xFF0F172A);

  static const Color secondaryTeal = Color(0xFF0D9488);
  static const Color indigoAccent = violetAccent;
  static const Color restrictedAmber = warningAmber;

  static LinearGradient azureHeroGradient({bool isDark = false}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF1E3A8A), Color(0xFF172554)]
            : const [Color(0xFF2563EB), Color(0xFF1D4ED8)],
      );

  static LinearGradient azureSheetGradient({bool isDark = false}) =>
      azureHeroGradient(isDark: isDark);

  static const LinearGradient cyanButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
  );

  static const LinearGradient amberButtonGradient = cyanButtonGradient;
  static const LinearGradient iconCircleGradient = cyanButtonGradient;
}
