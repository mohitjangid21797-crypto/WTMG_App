import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/academic_rank.dart';
import '../../data/models/account_status.dart';
import '../../data/models/app_user.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

class PeopleRolesScreen extends StatefulWidget {
  const PeopleRolesScreen({super.key});

  @override
  State<PeopleRolesScreen> createState() => _PeopleRolesScreenState();
}

class _PeopleRolesScreenState extends State<PeopleRolesScreen> {
  bool _loading = false;
  String? _error;
  bool _loadedOnce = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      final appState = AppStateScope.of(context);
      if (appState.canManageUsersOrApprovals) {
        _refresh(appState);
      }
    }
  }

  Future<void> _refresh(AppState appState) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final err = await appState.loadAdminUsers();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _error = err;
    });
  }

  Future<void> _editMemberRank(
    BuildContext context,
    AppState appState,
    AppUser user,
  ) async {
    var selectedRank = user.academicRank;
    final messenger = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: Text('Update ${user.displayName}'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Approved Academic Rank',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<AcademicRank>(
                      initialValue: selectedRank,
                      isExpanded: true,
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
                      onChanged: (v) {
                        if (v != null) setDialogState(() => selectedRank = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Owner & Developer roles are strictly allowlist-enforced by the server. Verified approved PhD Scholars automatically receive Category Admin.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                final res = await appState.updateMemberApprovedRank(
                  userId: user.id,
                  approvedRank: selectedRank,
                );
                messenger.showSnackBar(
                  SnackBar(content: Text(res.message)),
                );
              },
              child: const Text('Save Rank'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeactivate(
    BuildContext context,
    AppState appState,
    AppUser user,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: Text('Deactivate ${user.displayName}?'),
        content: const Text(
          'This immediately revokes all active sessions for this user and blocks workspace access. The server prevents deactivating the last active Owner.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final res = await appState.deactivateMember(user.id);
      messenger.showSnackBar(SnackBar(content: Text(res.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final danger = AppColors.danger(isDark);
    final isOwner = appState.userState.currentUser.isOwner;

    if (!appState.canManageUsersOrApprovals) {
      return Scaffold(
        appBar: AppBar(title: const Text('People & Roles')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Owner or Developer',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('People & Roles'),
        actions: [
          IconButton(
            tooltip: 'Refresh directory',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loading ? null : () => _refresh(appState),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_loading) const LinearProgressIndicator(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                AppCard(
                  backgroundColor: danger.withAlpha(24),
                  child: Text(
                    _error!,
                    style: TextStyle(color: danger, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
              const AppSectionHeader(
                title: 'Group Directory & Server Role Policy',
                subtitle:
                    'Owners can adjust approved academic rank or deactivate accounts. Allowlist & Category Admin rules are enforced server-side.',
              ),
              ...appState.userState.users.map(
                (user) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          backgroundColor: user.avatarColor,
                          foregroundColor: Colors.white,
                          child: Text(user.initials),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                user.emailPlaceholder,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.mutedText(isDark),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  StatusChip(
                                    label: user.academicRank.label,
                                    color: theme.colorScheme.primary,
                                  ),
                                  StatusChip(
                                    label: user.accountStatus.label,
                                    color: user.accountStatus ==
                                            AccountState.approved
                                        ? AppColors.success(isDark)
                                        : AppColors.warning(isDark),
                                  ),
                                  ...user.effectiveAdminRoles.map(
                                    (r) => StatusChip(
                                      label: 'Admin: ${r.label}',
                                      color: theme.colorScheme.tertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (isOwner) ...[
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Update approved academic rank',
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 34,
                                  minHeight: 34,
                                ),
                                icon: const Icon(Icons.edit_outlined, size: 19),
                                onPressed: () =>
                                    _editMemberRank(context, appState, user),
                              ),
                              if (user.id != appState.userState.currentUser.id &&
                                  user.accountStatus != AccountState.deactivated)
                                IconButton(
                                  tooltip: 'Deactivate account',
                                  visualDensity: VisualDensity.compact,
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 34,
                                    minHeight: 34,
                                  ),
                                  icon: Icon(
                                    Icons.block_outlined,
                                    size: 19,
                                    color: danger,
                                  ),
                                  onPressed: () =>
                                      _confirmDeactivate(context, appState, user),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
