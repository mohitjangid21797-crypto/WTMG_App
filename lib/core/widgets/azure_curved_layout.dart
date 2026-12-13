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
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onAvatarTap,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(42),
                  ),
                  child: Container(
                    width: 96,
                    height: 76,
                    padding: const EdgeInsets.only(top: 14, right: 18),
                    alignment: Alignment.topRight,
                    decoration: BoxDecoration(
                      gradient: AppColors.azureHeroGradient(isDark: isDark),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(42),
                      ),
                      boxShadow: isDark
                          ? null
                          : [
                              BoxShadow(
                                color: AppColors.azurePrimary.withAlpha(65),
                                blurRadius: 14,
                                offset: const Offset(-2, 4),
                              ),
                            ],
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withAlpha(235),
                          width: 1.8,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 17,
                        backgroundColor: avatarColor ?? AppColors.azureDeep,
                        foregroundColor: Colors.white,
                        child: Text(
                          avatarInitials!,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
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
                              fontSize: 27,
                              letterSpacing: -0.6,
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
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? AppColors.darkSurfaceSubtle
                                          : AppColors.azureSoftFill,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      dateLabel!,
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: isDark
                                            ? AppColors.darkMutedText
                                            : AppColors.azureDeep,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.end,
                                    ),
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
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient:
                                AppColors.azureHeroGradient(isDark: isDark),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.azurePrimary.withAlpha(95),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            child: InkWell(
                              onTap: onAddTap,
                              borderRadius: BorderRadius.circular(14),
                              child: const SizedBox(
                                width: 46,
                                height: 46,
                                child: Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 25,
                                ),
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
        gradient: AppColors.azureSheetGradient(isDark: isDark),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(36),
          topRight: Radius.circular(14),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.azureDeep.withAlpha(32),
                  blurRadius: 18,
                  offset: const Offset(0, -4),
                ),
              ],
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
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minWidth: 54),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            gradient: selected
                ? AppColors.azureHeroGradient(isDark: isDark)
                : null,
            color: selected
                ? null
                : (isDark ? AppColors.darkSurfaceSubtle : Colors.white),
            borderRadius: BorderRadius.circular(15),
            border: selected
                ? null
                : Border.all(
                    color: mutedBorder ?? AppColors.azureBorder,
                    width: 1.2,
                  ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.azurePrimary.withAlpha(80),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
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
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? Colors.white.withAlpha(230)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                  ),
                  if (hasDot) ...[
                    const SizedBox(width: 4),
                    Container(
                      width: 5,
                      height: 5,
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
