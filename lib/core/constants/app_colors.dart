import 'package:material_ui/material_ui.dart';

class AppColors {
  // Signature Azure & Sky palette
  static const Color seedPrimary = Color(0xFF368CE7);
  static const Color azureGradientStart = Color(0xFF53A6F7);
  static const Color azurePrimary = Color(0xFF368CE7);
  static const Color azureDeep = Color(0xFF216BC4);
  static const Color azureSoftFill = Color(0xFFEAF3FD);
  static const Color azureIconCircle = Color(0xFF8CC1F6);
  static const Color azureIconCircleEnd = Color(0xFF5BA4EE);
  static const Color azureBorder = Color(0xFFC9DDF4);

  // Dark-mode Azure sheet stops
  static const Color darkSheetStart = Color(0xFF1E416E);
  static const Color darkSheetEnd = Color(0xFF142B4B);

  // Semantic accents
  static const Color secondaryTeal = Color(0xFF0D9488);
  static const Color indigoAccent = Color(0xFF5B6AD0);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color dangerRed = Color(0xFFDC2626);
  static const Color successGreen = Color(0xFF16A34A);
  static const Color restrictedAmber = Color(0xFFD97706);

  // Light surfaces & ink (cool mist canvas vs pure white elevated cards)
  static const Color charcoalInk = Color(0xFF182230);
  static const Color slateLabel = Color(0xFF60748E);
  static const Color lightCanvas = Color(0xFFF4F7FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFEEF4FB);
  static const Color lightBorder = Color(0xFFDCE6F2);
  static const Color lightMutedText = Color(0xFF64778F);

  // Dark surfaces & ink
  static const Color darkCanvas = Color(0xFF0A121E);
  static const Color darkSurface = Color(0xFF121D2E);
  static const Color darkSurfaceSubtle = Color(0xFF1A283E);
  static const Color darkBorder = Color(0xFF263954);
  static const Color darkMutedText = Color(0xFF97ACC6);

  static LinearGradient azureHeroGradient({bool isDark = false}) =>
      LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [darkSheetStart, darkSheetEnd]
            : const [azureGradientStart, azurePrimary, azureDeep],
      );

  static LinearGradient azureSheetGradient({bool isDark = false}) =>
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? const [darkSheetStart, darkSheetEnd]
            : const [azureGradientStart, azurePrimary, Color(0xFF2D7ED8)],
      );

  static const LinearGradient iconCircleGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [azureIconCircle, azureIconCircleEnd],
  );
}
