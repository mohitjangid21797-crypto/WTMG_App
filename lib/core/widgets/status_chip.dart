import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../data/models/task_priority.dart';
import '../../data/models/task_status.dart';
import '../constants/app_colors.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.color,
    this.icon,
    this.useDot = false,
  });

  factory StatusChip.fromStatus(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return StatusChip(
          label: status.label,
          color: AppColors.lightMutedText,
          useDot: true,
        );
      case TaskStatus.inProgress:
        return StatusChip(
          label: status.label,
          color: AppColors.navyPrimary,
          useDot: true,
        );
      case TaskStatus.inReview:
        return StatusChip(
          label: status.label,
          color: AppColors.reviewLight,
          useDot: true,
        );
      case TaskStatus.done:
        return StatusChip(
          label: status.label,
          color: AppColors.emeraldProgress,
          useDot: true,
        );
      case TaskStatus.blocked:
        return StatusChip(
          label: status.label,
          color: AppColors.errorLight,
          useDot: true,
        );
    }
  }

  factory StatusChip.fromPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return StatusChip(
          label: priority.label,
          color: AppColors.emeraldProgress,
          useDot: true,
        );
      case TaskPriority.medium:
        return StatusChip(
          label: priority.label,
          color: AppColors.reviewLight,
          useDot: true,
        );
      case TaskPriority.high:
        return StatusChip(
          label: priority.label,
          color: AppColors.errorLight,
          useDot: true,
        );
      case TaskPriority.urgent:
        return StatusChip(
          label: priority.label,
          color: AppColors.errorLight,
          useDot: true,
        );
    }
  }

  final String label;
  final Color color;
  final IconData? icon;
  final bool useDot;

  Color _resolveAdaptiveColor(bool isDark) {
    if (!isDark) return color;
    if (color == AppColors.navyPrimary || color == AppColors.canalLightHover) {
      return AppColors.navyDarkAccent;
    }
    if (color == AppColors.emeraldProgress || color == AppColors.doneLight) {
      return AppColors.emeraldDark;
    }
    if (color == AppColors.reviewLight) return AppColors.reviewDark;
    if (color == AppColors.errorLight) return AppColors.errorDark;
    if (color == AppColors.violetLight) return AppColors.violetDark;
    if (color == AppColors.lightMutedText) return AppColors.darkMutedText;
    return color;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveColor = _resolveAdaptiveColor(isDark);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: effectiveColor.withAlpha(isDark ? 36 : 18),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (useDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: effectiveColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 5.5),
          ] else if (icon != null) ...[
            Icon(icon, size: 12, color: effectiveColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: effectiveColor,
              fontWeight: FontWeight.w700,
              fontSize: 11,
              fontFeatures: AppTheme.tabularFeatures,
            ),
          ),
        ],
      ),
    );
  }
}
