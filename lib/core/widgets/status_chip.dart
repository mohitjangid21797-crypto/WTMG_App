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
          color: const Color(0xFF475569),
          icon: Icons.radio_button_unchecked,
        );
      case TaskStatus.inProgress:
        return StatusChip(
          label: status.label,
          color: AppColors.seedPrimary,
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
          color: const Color(0xFF64748B),
        );
      case TaskPriority.medium:
        return StatusChip(
          label: priority.label,
          color: AppColors.secondaryTeal,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withAlpha(65)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
