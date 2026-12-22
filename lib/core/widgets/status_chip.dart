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
  });

  factory StatusChip.fromStatus(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return StatusChip(
          label: status.label,
          color: AppColors.lightMutedText,
          icon: Icons.radio_button_unchecked_rounded,
        );
      case TaskStatus.inProgress:
        return StatusChip(
          label: status.label,
          color: AppColors.canalLight,
          icon: Icons.timelapse_rounded,
        );
      case TaskStatus.inReview:
        return StatusChip(
          label: status.label,
          color: AppColors.reviewLight,
          icon: Icons.rate_review_outlined,
        );
      case TaskStatus.done:
        return StatusChip(
          label: status.label,
          color: AppColors.doneLight,
          icon: Icons.check_circle_outline_rounded,
        );
      case TaskStatus.blocked:
        return StatusChip(
          label: status.label,
          color: AppColors.errorLight,
          icon: Icons.block_rounded,
        );
    }
  }

  factory StatusChip.fromPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return StatusChip(
          label: priority.label,
          color: AppColors.lightMutedText,
          icon: Icons.arrow_downward_rounded,
        );
      case TaskPriority.medium:
        return StatusChip(
          label: priority.label,
          color: AppColors.canalLight,
          icon: Icons.drag_handle_rounded,
        );
      case TaskPriority.high:
        return StatusChip(
          label: priority.label,
          color: AppColors.reviewLight,
          icon: Icons.arrow_upward_rounded,
        );
      case TaskPriority.urgent:
        return StatusChip(
          label: priority.label,
          color: AppColors.errorLight,
          icon: Icons.priority_high_rounded,
        );
    }
  }

  final String label;
  final Color color;
  final IconData? icon;

  Color _resolveAdaptiveColor(bool isDark) {
    if (!isDark) return color;
    if (color == AppColors.canalLight || color == AppColors.canalLightHover) {
      return AppColors.canalDark;
    }
    if (color == AppColors.doneLight) return AppColors.doneDark;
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: effectiveColor.withAlpha(isDark ? 28 : 16),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11.5, color: effectiveColor),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: effectiveColor,
                fontWeight: FontWeight.w600,
                fontSize: 11,
                letterSpacing: 0.05,
                fontFeatures: AppTheme.tabularFeatures,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
