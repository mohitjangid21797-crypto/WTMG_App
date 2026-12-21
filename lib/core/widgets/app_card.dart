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
    this.borderRadius = 16,
    this.showShadow = false,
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
          color: borderColor ??
              (isDark
                  ? AppColors.darkBorder
                  : AppColors.lightBorder),
          width: 1,
        ),
        boxShadow: showShadow
            ? (isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(42),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withAlpha(8),
                      blurRadius: 6,
                      offset: const Offset(0, 1),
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
                hoverColor: accent.withAlpha(isDark ? 18 : 10),
                splashColor: accent.withAlpha(isDark ? 28 : 18),
                child: content,
              )
            : content,
      ),
    );
  }
}
