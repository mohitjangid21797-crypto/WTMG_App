import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.backgroundColor,
    this.borderColor,
    this.borderRadius = 18,
    this.showShadow = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? backgroundColor;
  final Color? borderColor;
  final double borderRadius;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);
    final content = Padding(padding: padding, child: child);
    final accent = AppColors.accent(isDark);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? theme.colorScheme.outlineVariant,
          width: 1,
        ),
        boxShadow: showShadow
            ? (isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(80),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppColors.lightPrimaryInk.withAlpha(10),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ])
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                hoverColor: accent.withAlpha(14),
                splashColor: accent.withAlpha(22),
                child: content,
              )
            : content,
      ),
    );
  }
}
