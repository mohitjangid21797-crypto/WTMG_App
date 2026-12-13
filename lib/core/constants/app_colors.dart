import 'package:material_ui/material_ui.dart';

class AppColors {
  // Primary Deep Petrol-Teal & Warm Apricot-Orange palette
  static const Color tealDeep = Color(0xFF1A434E);
  static const Color tealDarker = Color(0xFF13333C);
  static const Color tealRingTint = Color(0xFF235260);
  static const Color tealTrack = Color(0xFF3A626E);

  static const Color amberAccent = Color(0xFFF5A64B);
  static const Color amberDeep = Color(0xFFE08C2E);
  static const Color amberSoft = Color(0xFFFDEBD6);
  static const Color amberHalo = Color(0xFFFCE6CA);

  static const Color peachCard = Color(0xFFFCEBDD);
  static const Color peachRingTint = Color(0xFFF5DFCA);

  // Unified aliases used across existing modules
  static const Color seedPrimary = tealDeep;
  static const Color azureGradientStart = Color(0xFF22515E);
  static const Color azurePrimary = tealDeep;
  static const Color azureDeep = tealDarker;
  static const Color azureSoftFill = peachCard;
  static const Color azureIconCircle = amberAccent;
  static const Color azureIconCircleEnd = amberDeep;
  static const Color azureBorder = Color(0xFFE5EAF0);

  // Dark-mode hero stops
  static const Color darkSheetStart = Color(0xFF1A3A44);
  static const Color darkSheetEnd = Color(0xFF112830);

  // Semantic accents
  static const Color secondaryTeal = Color(0xFF1F6E7A);
  static const Color indigoAccent = Color(0xFF4F5D95);
  static const Color warningAmber = Color(0xFFF5A64B);
  static const Color dangerRed = Color(0xFFDC3B3B);
  static const Color successGreen = Color(0xFF1D9A5F);
  static const Color restrictedAmber = Color(0xFFE08C2E);

  // Light surfaces & ink
  static const Color charcoalInk = Color(0xFF18363F);
  static const Color slateLabel = Color(0xFF7B8994);
  static const Color lightCanvas = Color(0xFFF7F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF1F4F7);
  static const Color lightBorder = Color(0xFFE5EAF0);
  static const Color lightMutedText = Color(0xFF818F9A);

  // Dark surfaces & ink
  static const Color darkCanvas = Color(0xFF0E181D);
  static const Color darkSurface = Color(0xFF15252C);
  static const Color darkSurfaceSubtle = Color(0xFF1D323B);
  static const Color darkPeachCard = Color(0xFF282320);
  static const Color darkBorder = Color(0xFF293F48);
  static const Color darkMutedText = Color(0xFF9AB0BA);

  static LinearGradient azureHeroGradient({bool isDark = false}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [darkSheetStart, darkSheetEnd]
            : const [Color(0xFF1F4E5B), tealDeep, tealDarker],
      );

  static LinearGradient azureSheetGradient({bool isDark = false}) =>
      azureHeroGradient(isDark: isDark);

  static const LinearGradient amberButtonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF9B35E), amberAccent],
  );

  static const LinearGradient iconCircleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF9B35E), amberAccent],
  );
}
