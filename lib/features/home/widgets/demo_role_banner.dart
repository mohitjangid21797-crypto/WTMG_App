import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/app_card.dart';
import '../../../data/models/academic_rank.dart';
import '../../../data/models/admin_role.dart';
import '../../../state/app_state.dart';

class DemoRoleBanner extends StatelessWidget {
  const DemoRoleBanner({super.key});

  void _openRoleSwitcherSheet(BuildContext context) {
    final appState = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: appState,
          builder: (context, _) {
            final theme = Theme.of(context);
            final isDark = theme.brightness == Brightness.dark;
            final currentUser = appState.userState.currentUser;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Switch Active User & Role',
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            Navigator.of(context).pushNamed(RouteNames.team);
                          },
                          icon: const Icon(Icons.groups_outlined, size: 18),
                          label: const Text('Manage Team'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      AppStrings.simulatedRoleNotice,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Workspace Member',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    ...appState.userState.users.map((u) {
                      final selected = u.id == currentUser.id;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: AppCard(
                          padding: EdgeInsets.zero,
                          borderRadius: 14,
                          borderColor: selected
                              ? AppColors.cyanPrimary
                              : theme.colorScheme.outlineVariant,
                          backgroundColor: selected
                              ? (isDark
                                  ? AppColors.cyanSoft
                                  : AppColors.peachCard)
                              : null,
                          child: ListTile(
                            dense: true,
                            leading: CircleAvatar(
                              radius: 18,
                              backgroundColor: u.avatarColor,
                              foregroundColor: Colors.white,
                              child: Text(
                                u.initials,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(
                              u.displayName,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                            subtitle: Text(u.academicRank.label),
                            trailing: selected
                                ? const Icon(
                                    Icons.check_circle,
                                    color: AppColors.cyanPrimary,
                                  )
                                : null,
                            onTap: () =>
                                appState.userState.switchCurrentUser(u.id),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<AcademicRank>(
                      key: ValueKey(
                        '${currentUser.id}-${currentUser.academicRank.name}',
                      ),
                      initialValue: currentUser.academicRank,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Academic Rank',
                      ),
                      items: AcademicRank.values
                          .map(
                            (r) => DropdownMenuItem(
                              value: r,
                              child: Text(
                                r.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (r) {
                        if (r != null) {
                          appState.userState.setCurrentUserRank(r);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Admin Roles (separate from rank)',
                      style: theme.textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AdminRole.values.map((role) {
                        final active = currentUser.hasAdminRole(role);
                        return FilterChip(
                          label: Text(role.label),
                          selected: active,
                          onSelected: (_) =>
                              appState.userState.toggleCurrentUserAdminRole(role),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final currentUser = appState.userState.currentUser;
    final groupName = appState.userState.groupDetails.groupName.trim();
    final adminText = currentUser.adminRoles.isEmpty
        ? 'Member view'
        : currentUser.adminRoles.map((r) => r.label).join(', ');

    final isDark = theme.brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      borderColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
      showShadow: true,
      onTap: () => _openRoleSwitcherSheet(context),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.cyanPrimary,
                width: 1.6,
              ),
            ),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: currentUser.avatarColor,
              foregroundColor: Colors.white,
              child: Text(
                currentUser.initials,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  currentUser.displayName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    currentUser.academicRank.shortLabel,
                    adminText,
                    if (groupName.isNotEmpty) groupName,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                    fontSize: 11.5,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cyanSoft : AppColors.peachCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.cyanPrimary.withAlpha(isDark ? 90 : 75),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.swap_horiz_rounded,
                  size: 15,
                  color: isDark ? AppColors.cyanPrimary : AppColors.cyanDeep,
                ),
                const SizedBox(width: 4),
                Text(
                  'Switch',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isDark ? AppColors.cyanGlow : AppColors.cyanDeep,
                    fontWeight: FontWeight.w800,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
