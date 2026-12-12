import 'package:flutter/material.dart';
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
          color: Colors.blueGrey,
          icon: Icons.radio_button_unchecked,
        );
      case TaskStatus.inProgress:
        return StatusChip(
          label: status.label,
          color: AppColors.seedPrimary,
          icon: Icons.timelapse,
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
          icon: Icons.check_circle_outline,
        );
      case TaskStatus.blocked:
        return StatusChip(
          label: status.label,
          color: AppColors.dangerRed,
          icon: Icons.block,
        );
    }
  }

  factory StatusChip.fromPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return StatusChip(label: priority.label, color: Colors.blueGrey);
      case TaskPriority.medium:
        return StatusChip(label: priority.label, color: AppColors.secondaryTeal);
      case TaskPriority.high:
        return StatusChip(label: priority.label, color: AppColors.warningAmber);
      case TaskPriority.urgent:
        return StatusChip(label: priority.label, color: AppColors.dangerRed);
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
        color: color.withAlpha(24),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(76)),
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
            ),
          ),
        ],
      ),
    );
  }
}
