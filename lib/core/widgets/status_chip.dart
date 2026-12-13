import 'package:material_ui/material_ui.dart';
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
          color: AppColors.darkMutedText,
          icon: Icons.radio_button_unchecked,
        );
      case TaskStatus.inProgress:
        return StatusChip(
          label: status.label,
          color: AppColors.cyanPrimary,
          icon: Icons.timelapse_rounded,
        );
      case TaskStatus.inReview:
        return StatusChip(
          label: status.label,
          color: AppColors.warningAmber,
          icon: Icons.rate_review_outlined,
        );
      case TaskStatus.done:
        return StatusChip(
          label: status.label,
          color: AppColors.successGreen,
          icon: Icons.check_circle_outline_rounded,
        );
      case TaskStatus.blocked:
        return StatusChip(
          label: status.label,
          color: AppColors.dangerRed,
          icon: Icons.block_rounded,
        );
    }
  }

  factory StatusChip.fromPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return StatusChip(
          label: priority.label,
          color: AppColors.darkMutedText,
        );
      case TaskPriority.medium:
        return StatusChip(
          label: priority.label,
          color: AppColors.violetAccent,
        );
      case TaskPriority.high:
        return StatusChip(
          label: priority.label,
          color: AppColors.warningAmber,
        );
      case TaskPriority.urgent:
        return StatusChip(
          label: priority.label,
          color: AppColors.dangerRed,
        );
    }
  }

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveColor = isDark &&
            (color == AppColors.tealDeep || color == AppColors.cyanDeep)
        ? AppColors.cyanPrimary
        : color;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: effectiveColor.withAlpha(isDark ? 34 : 22),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: effectiveColor.withAlpha(isDark ? 88 : 54),
          width: 0.9,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: effectiveColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: effectiveColor,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
