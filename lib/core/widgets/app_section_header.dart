import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.seeAllLabel,
    this.onSeeAllTap,
    this.bottomSpacing = 10,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final String? seeAllLabel;
  final VoidCallback? onSeeAllTap;
  final double bottomSpacing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final linkColor = AppColors.accent(isDark);
    final effectiveTrailing = trailing ??
        (onSeeAllTap != null
            ? InkWell(
                onTap: onSeeAllTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        seeAllLabel ?? 'See All',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: linkColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14,
                        color: linkColor,
                      ),
                    ],
                  ),
                ),
              )
            : null);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomSpacing),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final headerText = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  letterSpacing: -0.25,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12.5,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          );

          if (effectiveTrailing == null) {
            return headerText;
          }

          if (constraints.maxWidth < 380) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                headerText,
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: effectiveTrailing,
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: headerText),
              const SizedBox(width: 12),
              effectiveTrailing,
            ],
          );
        },
      ),
    );
  }
}
