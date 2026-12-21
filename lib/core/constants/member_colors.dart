import 'package:material_ui/material_ui.dart';
import '../../data/models/task.dart';
import '../../data/models/task_status.dart';
import 'app_colors.dart';

/// Deterministic, high-contrast color coding for workspace members and task
/// statuses so the same person and task always retain the same identifying
/// color across Dashboard, Calendar, and task lists.
class MemberColors {
  static const List<Color> lightPalette = [
    Color(0xFF2563EB), // Blue
    Color(0xFF16A34A), // Green
    Color(0xFF7C3AED), // Purple
    Color(0xFFEA580C), // Orange
    Color(0xFF0D9488), // Teal
    Color(0xFFE11D48), // Rose
    Color(0xFF4F46E5), // Indigo
    Color(0xFFD97706), // Amber
    Color(0xFF0284C7), // Sky
    Color(0xFF059669), // Emerald
  ];

  static const List<Color> darkPalette = [
    Color(0xFF60A5FA), // Blue
    Color(0xFF4ADE80), // Green
    Color(0xFFA78BFA), // Purple
    Color(0xFFFB923C), // Orange
    Color(0xFF2DD4BF), // Teal
    Color(0xFFFB7185), // Rose
    Color(0xFF818CF8), // Indigo
    Color(0xFFFBBF24), // Amber
    Color(0xFF38BDF8), // Sky
    Color(0xFF34D399), // Emerald
  ];

  /// Stable FNV-1a 32-bit hash so color assignment never changes across
  /// app restarts, platforms, or rebuilds.
  static int _stableHash(String key) {
    final normalized = key.trim().toLowerCase();
    var hash = 0x811c9dc5;
    for (var i = 0; i < normalized.length; i++) {
      hash ^= normalized.codeUnitAt(i);
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash;
  }

  /// Returns the deterministic identifying color for a user ID.
  static Color colorForUserId(String userId, {bool isDark = false}) {
    final palette = isDark ? darkPalette : lightPalette;
    if (userId.trim().isEmpty) {
      return palette.first;
    }
    return palette[_stableHash(userId) % palette.length];
  }

  /// Returns the identifying color for a task based on its primary assignee
  /// (falling back to the task owner when unassigned).
  static Color colorForTask(Task task, {bool isDark = false}) {
    final key =
        task.assigneeIds.isNotEmpty ? task.assigneeIds.first : task.ownerId;
    return colorForUserId(key, isDark: isDark);
  }

  /// Subtle background tint paired with [color] for calendar chips and badges.
  static Color softTint(Color color, {bool isDark = false}) {
    return color.withAlpha(isDark ? 48 : 26);
  }

  /// High-contrast border color paired with [color].
  static Color borderTint(Color color, {bool isDark = false}) {
    return color.withAlpha(isDark ? 125 : 95);
  }

  /// Semantic indicator color for a task's workflow status.
  static Color statusColor(TaskStatus status, {bool isDark = false}) {
    switch (status) {
      case TaskStatus.todo:
        return AppColors.mutedText(isDark);
      case TaskStatus.inProgress:
        return AppColors.accent(isDark);
      case TaskStatus.inReview:
        return AppColors.warning(isDark);
      case TaskStatus.done:
        return AppColors.success(isDark);
      case TaskStatus.blocked:
        return AppColors.danger(isDark);
    }
  }

  /// Semantic icon for a task's workflow status.
  static IconData statusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return Icons.radio_button_unchecked_rounded;
      case TaskStatus.inProgress:
        return Icons.timelapse_rounded;
      case TaskStatus.inReview:
        return Icons.rate_review_outlined;
      case TaskStatus.done:
        return Icons.check_circle_rounded;
      case TaskStatus.blocked:
        return Icons.block_rounded;
    }
  }

  /// Picks white or near-black foreground text for guaranteed contrast.
  static Color onColor(Color background) {
    final luminance = background.computeLuminance();
    return luminance > 0.55 ? const Color(0xFF0F172A) : Colors.white;
  }
}
