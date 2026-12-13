import 'package:material_ui/material_ui.dart';
import '../constants/app_colors.dart';

/// Top header block with the signature curved azure corner avatar tab,
/// notification/action controls, bold headline, and rounded square '+' button.
class AzureCurvedTopHeader extends StatelessWidget {
  const AzureCurvedTopHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.dateLabel,
    this.leadingAction,
    this.secondaryAction,
    this.avatarInitials,
    this.avatarColor,
    this.onAvatarTap,
    this.onAddTap,
    this.addTooltip = 'Create new',
    this.bottomChild,
  });

  final String title;
  final String subtitle;
  final String? dateLabel;
  final Widget? leadingAction;
  final Widget? secondaryAction;
  final String? avatarInitials;
  final Color? avatarColor;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onAddTap;
  final String addTooltip;
  final Widget? bottomChild;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final headerBg = isDark ? AppColors.darkSurface : Colors.white;

    return Container(
      color: headerBg,
      child: Stack(
        children: [
          if (avatarInitials != null)
            Positioned(
              top: 0,
              right: 0,
              child: GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 96,
                  height: 76,
                  padding: const EdgeInsets.only(top: 14, right: 18),
                  alignment: Alignment.topRight,
                  decoration: const BoxDecoration(
                    color: AppColors.azurePrimary,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(42),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: avatarColor ?? AppColors.azureDeep,
                      foregroundColor: Colors.white,
                      child: Text(
                        avatarInitials!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    right: avatarInitials != null ? 84 : 0,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: avatarInitials != null ? 48 : 0,
                    ),
                    child: Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ?leadingAction,
                        ?secondaryAction,
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                              fontSize: 26,
                              letterSpacing: -0.5,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  subtitle,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (dateLabel != null) ...[
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    dateLabel!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (onAddTap != null) ...[
                      const SizedBox(width: 14),
                      Tooltip(
                        message: addTooltip,
                        child: Material(
                          color: AppColors.azurePrimary,
                          borderRadius: BorderRadius.circular(14),
                          elevation: 3,
                          shadowColor: AppColors.azurePrimary.withAlpha(110),
                          child: InkWell(
                            onTap: onAddTap,
                            borderRadius: BorderRadius.circular(14),
                            child: const SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(
                                Icons.add_rounded,
                                color: Colors.white,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (bottomChild != null) ...[
                  const SizedBox(height: 16),
                  bottomChild!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lower azure curved sheet holding white task/list/project cards.
class AzureCurvedSheet extends StatelessWidget {
  const AzureCurvedSheet({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 22, 16, 88),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A3A63) : AppColors.azurePrimary,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(34),
          topRight: Radius.circular(12),
        ),
      ),
      padding: padding,
      child: child,
    );
  }
}

/// Horizontal selectable day strip matching the '01 M / 02 T / 03 W' date tiles.
class AzureDayTile {
  const AzureDayTile({
    required this.date,
    required this.dayNumber,
    required this.weekdayShort,
    this.hasTasks = false,
  });

  final DateTime date;
  final String dayNumber;
  final String weekdayShort;
  final bool hasTasks;
}

class AzureDateStrip extends StatelessWidget {
  const AzureDateStrip({
    super.key,
    required this.days,
    required this.selectedDate,
    required this.onSelect,
    this.showAllChip = true,
  });

  final List<AzureDayTile> days;
  final DateTime? selectedDate;
  final ValueChanged<DateTime?> onSelect;
  final bool showAllChip;

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 68,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (showAllChip)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _DayButton(
                topLabel: 'All',
                bottomLabel: 'Tasks',
                selected: selectedDate == null,
                hasDot: false,
                onTap: () => onSelect(null),
              ),
            ),
          ...days.map((d) {
            final selected =
                selectedDate != null && _sameDay(d.date, selectedDate!);
            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: _DayButton(
                topLabel: d.dayNumber,
                bottomLabel: d.weekdayShort,
                selected: selected,
                hasDot: d.hasTasks,
                onTap: () => onSelect(selected ? null : d.date),
                mutedBorder: theme.colorScheme.outlineVariant,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _DayButton extends StatelessWidget {
  const _DayButton({
    required this.topLabel,
    required this.bottomLabel,
    required this.selected,
    required this.hasDot,
    required this.onTap,
    this.mutedBorder,
  });

  final String topLabel;
  final String bottomLabel;
  final bool selected;
  final bool hasDot;
  final VoidCallback onTap;
  final Color? mutedBorder;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected ? AppColors.azurePrimary : theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      elevation: selected ? 2 : 0,
      shadowColor: AppColors.azurePrimary.withAlpha(90),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minWidth: 54),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: selected
                ? null
                : Border.all(
                    color: mutedBorder ?? AppColors.azureBorder,
                    width: 1.2,
                  ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                topLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.white : theme.colorScheme.onSurface,
                  height: 1.1,
                ),
                maxLines: 1,
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    bottomLabel,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? Colors.white.withAlpha(225)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                  ),
                  if (hasDot) ...[
                    const SizedBox(width: 3),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color:
                            selected ? Colors.white : AppColors.azurePrimary,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
