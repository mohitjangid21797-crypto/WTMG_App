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
    this.borderRadius = 20,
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

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? theme.colorScheme.surface,
        borderRadius: radius,
        border: Border.all(
          color: borderColor ??
              theme.colorScheme.outlineVariant.withAlpha(isDark ? 210 : 150),
          width: 1,
        ),
        boxShadow: showShadow
            ? (isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withAlpha(70),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: AppColors.charcoalInk.withAlpha(10),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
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
                hoverColor: AppColors.cyanPrimary.withAlpha(16),
                splashColor: AppColors.cyanPrimary.withAlpha(26),
                child: content,
              )
            : content,
      ),
    );
  }
}
