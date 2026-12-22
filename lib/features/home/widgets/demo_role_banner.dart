import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/navigation/route_names.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../state/app_state.dart';

class DemoRoleBanner extends StatelessWidget {
  const DemoRoleBanner({super.key});

  void _openAccountSummarySheet(BuildContext context) {
    final appState = AppStateScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final isDark = theme.brightness == Brightness.dark;
        final accent = AppColors.accent(isDark);
        final currentUser = appState.userState.currentUser;
        final roles = currentUser.effectiveAdminRoles;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            24 + MediaQuery.viewInsetsOf(sheetContext).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                appState.isDemoMode
                    ? 'Local Demo Session'
                    : 'Signed-In Account & Capabilities',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                appState.isDemoMode
                    ? 'Local demo mode is not an authenticated workspace session. Entered details are unverified and no admin privileges are granted.'
                    : 'Academic rank and administrative capabilities are enforced by the workspace server and cannot be changed locally.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.mutedText(isDark),
                ),
              ),
              const SizedBox(height: 14),
              AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentUser.displayName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currentUser.emailPlaceholder.isEmpty
                          ? 'Local workspace'
                          : currentUser.emailPlaceholder,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText(isDark),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusChip(
                          label: appState.isDemoMode
                              ? 'Local Demo (Unauthenticated)'
                              : appState.accountState.label,
                          color: appState.isDemoMode || appState.isOfflineCached
                              ? AppColors.warning(isDark)
                              : AppColors.success(isDark),
                        ),
                        StatusChip(
                          label: currentUser.academicRank.label,
                          color: accent,
                        ),
                        if (roles.isEmpty)
                          StatusChip(
                            label: 'Standard Member',
                            color: AppColors.mutedText(isDark),
                          )
                        else
                          ...roles.map(
                            (r) => StatusChip(
                              label: r.label,
                              color: AppColors.violet(isDark),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final refreshButton = appState.isServerConfigured
                      ? OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(sheetContext).pop();
                            appState.refreshSessionStatus();
                          },
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label: const Text('Refresh Status'),
                        )
                      : null;
                  final settingsButton = FilledButton.icon(
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context)
                          .pushNamed(RouteNames.accountSettings);
                    },
                    icon: const Icon(Icons.manage_accounts_outlined, size: 18),
                    label: const Text('Account Settings'),
                  );

                  if (refreshButton != null && constraints.maxWidth < 310) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        settingsButton,
                        const SizedBox(height: 8),
                        refreshButton,
                      ],
                    );
                  }

                  return Row(
                    children: [
                      if (refreshButton != null) ...[
                        Expanded(child: refreshButton),
                        const SizedBox(width: 10),
                      ],
                      Expanded(child: settingsButton),
                    ],
                  );
                },
              ),
            ],
          ),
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
    final roles = currentUser.effectiveAdminRoles;
    final roleLabel = roles.isEmpty
        ? 'Member'
        : roles.map((r) => r.label).join(', ');

    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final statusColor = appState.isDemoMode || appState.isOfflineCached
        ? AppColors.warning(isDark)
        : accent;

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      backgroundColor: AppColors.surface(isDark),
      borderColor: AppColors.border(isDark),
      showShadow: true,
      onTap: () => _openAccountSummarySheet(context),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: statusColor,
                width: 1.5,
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
                    roleLabel,
                    if (groupName.isNotEmpty) groupName,
                  ].join(' · '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText(isDark),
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
              color: AppColors.subtleSurface(isDark),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: statusColor.withAlpha(isDark ? 105 : 85),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  appState.isDemoMode
                      ? Icons.visibility_outlined
                      : (appState.isOfflineCached
                          ? Icons.cloud_off_rounded
                          : Icons.verified_user_outlined),
                  size: 14,
                  color: statusColor,
                ),
                const SizedBox(width: 5),
                Text(
                  appState.isDemoMode
                      ? 'Demo'
                      : (appState.isOfflineCached
                          ? 'Offline'
                          : (appState.isLocalWorkspaceMode
                              ? 'Local'
                              : 'Verified')),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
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
