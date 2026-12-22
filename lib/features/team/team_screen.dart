import 'package:material_ui/material_ui.dart';
import '../../app/app_theme.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/member_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../data/models/app_user.dart';
import '../../state/app_state.dart';

/// Research Team directory with a single Add Member action, full member
/// management (add, edit, remove), and deterministic individual color coding.
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  Future<void> _showMemberDialog(
    BuildContext context,
    AppState appState, {
    AppUser? existingMember,
  }) async {
    final isEditing = existingMember != null;
    final nameController =
        TextEditingController(text: existingMember?.displayName ?? '');
    final emailController =
        TextEditingController(text: existingMember?.emailPlaceholder ?? '');
    final focusController =
        TextEditingController(text: existingMember?.researchFocus ?? '');
    String? supervisorId = (existingMember != null &&
            existingMember.supervisorIds.isNotEmpty)
        ? existingMember.supervisorIds.first
        : null;
    String? errorText;

    final eligibleSupervisors = appState.userState.users
        .where((u) => existingMember == null || u.id != existingMember.id)
        .toList();

    if (supervisorId != null &&
        !eligibleSupervisors.any((u) => u.id == supervisorId)) {
      supervisorId = null;
    }

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final isDark = Theme.of(ctx).brightness == Brightness.dark;
          return AlertDialog(
            insetPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            title: Text(isEditing ? 'Edit Team Member' : 'Add Team Member'),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          hintText: 'e.g., Dr. Elena Alvarez',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          hintText: 'name@university.edu',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: focusController,
                        decoration: const InputDecoration(
                          labelText: 'Research Focus',
                          hintText: 'e.g., Sediment transport & field hydrology',
                        ),
                      ),
                      if (eligibleSupervisors.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          initialValue: supervisorId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Supervisor (Optional)',
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                'None',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ...eligibleSupervisors.map(
                              (u) => DropdownMenuItem<String?>(
                                value: u.id,
                                child: Text(
                                  u.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) =>
                              setDialogState(() => supervisorId = v),
                        ),
                      ],
                      if (errorText != null) ...[
                        const SizedBox(height: 10),
                        Text(
                          errorText!,
                          style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                                color: AppColors.danger(isDark),
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () {
                  final name = nameController.text.trim();
                  final email = emailController.text.trim();
                  if (name.isEmpty) {
                    setDialogState(
                      () => errorText = 'Please enter a full name.',
                    );
                    return;
                  }
                  if (email.isNotEmpty && !email.contains('@')) {
                    setDialogState(
                      () => errorText = 'Please enter a valid email address.',
                    );
                    return;
                  }
                  Navigator.of(dialogContext).pop(true);
                },
                child: Text(isEditing ? 'Save Changes' : 'Add Member'),
              ),
            ],
          );
        },
      ),
    );

    if (saved == true && nameController.text.trim().isNotEmpty) {
      if (isEditing) {
        appState.updateTeamMember(
          existingMember.id,
          displayName: nameController.text.trim(),
          email: emailController.text.trim(),
          researchFocus: focusController.text.trim(),
          supervisorIds: supervisorId == null ? const [] : [supervisorId!],
        );
      } else {
        appState.addTeamMember(
          displayName: nameController.text.trim(),
          email: emailController.text.trim(),
          researchFocus: focusController.text.trim(),
          supervisorIds: supervisorId == null ? const [] : [supervisorId!],
        );
      }
    }

    nameController.dispose();
    emailController.dispose();
    focusController.dispose();
  }

  Future<void> _confirmRemoveMember(
    BuildContext context,
    AppState appState,
    AppUser member,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove Team Member?'),
        content: Text(
          'Remove ${member.displayName} from the team directory? Existing supervision links referencing this member will be cleared.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor:
                  AppColors.danger(Theme.of(dialogContext).brightness == Brightness.dark),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      appState.removeTeamMember(member.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Removed ${member.displayName}.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final muted = AppColors.mutedText(isDark);
    final users = appState.userState.users;
    final usersById = appState.userState.usersById;
    final currentUserId = appState.userState.currentUser.id;
    final canManageMembers =
        (!appState.isDemoMode && appState.isLocalWorkspaceMode) ||
            appState.canManageUsersOrApprovals;

    String mentorSummary(AppUser user) {
      final links = <String>[];
      if (user.supervisorIds.isNotEmpty) {
        final names = user.supervisorIds
            .map((id) => usersById[id]?.displayName ?? id)
            .join(', ');
        links.add('Supervisor: $names');
      }
      if (user.coSupervisorIds.isNotEmpty) {
        final names = user.coSupervisorIds
            .map((id) => usersById[id]?.displayName ?? id)
            .join(', ');
        links.add('Co-supervisor: $names');
      }
      if (user.mentorIds.isNotEmpty) {
        final names = user.mentorIds
            .map((id) => usersById[id]?.displayName ?? id)
            .join(', ');
        links.add('Mentor: $names');
      }
      return links.isEmpty
          ? 'Group leadership · No assigned supervisor'
          : links.join(' · ');
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Research Team'),
      ),
      floatingActionButton: canManageMembers
          ? FloatingActionButton.extended(
              onPressed: () => _showMemberDialog(context, appState),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Add Member'),
            )
          : null,
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.subtleSurface(isDark),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 17,
                      color: muted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Verified members appear after email verification and administrator approval. Personal lists and restricted tasks stay private.',
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppSectionHeader(
                title: 'Members & Supervision Links',
                subtitle: '${users.length} researchers',
              ),
              ...users.map((user) {
                final memberColor =
                    MemberColors.colorForUserId(user.id, isDark: isDark);
                final visibleAssignedCount = appState.visibleTasks
                    .where((t) => t.assigneeIds.contains(user.id))
                    .length;
                final menteeCount = users
                    .where(
                      (other) =>
                          other.id != user.id &&
                          (other.supervisorIds.contains(user.id) ||
                              other.coSupervisorIds.contains(user.id) ||
                              other.mentorIds.contains(user.id)),
                    )
                    .length;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(RouteNames.profile, arguments: user.id),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 21,
                          backgroundColor: memberColor,
                          foregroundColor: Colors.white,
                          child: Text(
                            user.initials,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      user.displayName,
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 15,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (canManageMembers) ...[
                                    IconButton(
                                      tooltip: 'Edit member',
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 34,
                                        minHeight: 34,
                                      ),
                                      icon: Icon(
                                        Icons.edit_outlined,
                                        size: 18,
                                        color: muted,
                                      ),
                                      onPressed: () => _showMemberDialog(
                                        context,
                                        appState,
                                        existingMember: user,
                                      ),
                                    ),
                                    if (user.id != currentUserId)
                                      IconButton(
                                        tooltip: 'Remove member',
                                        visualDensity: VisualDensity.compact,
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 34,
                                          minHeight: 34,
                                        ),
                                        icon: Icon(
                                          Icons.delete_outline_rounded,
                                          size: 18,
                                          color: AppColors.danger(isDark)
                                              .withAlpha(200),
                                        ),
                                        onPressed: () => _confirmRemoveMember(
                                          context,
                                          appState,
                                          user,
                                        ),
                                      ),
                                  ],
                                ],
                              ),
                              Wrap(
                                spacing: 8,
                                runSpacing: 2,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          color: memberColor,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        '$visibleAssignedCount visible ${visibleAssignedCount == 1 ? 'task' : 'tasks'}',
                                        style:
                                            theme.textTheme.labelSmall?.copyWith(
                                          color: AppColors.primaryText(isDark),
                                          fontWeight: FontWeight.w600,
                                          fontFeatures: AppTheme.tabularFeatures,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (menteeCount > 0)
                                    Text(
                                      '· Supervises $menteeCount',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: muted,
                                        fontWeight: FontWeight.w500,
                                        fontFeatures: AppTheme.tabularFeatures,
                                      ),
                                    ),
                                  ...user.effectiveAdminRoles.map(
                                    (role) => Text(
                                      '· ${role.label}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color: accent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (user.researchFocus.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  user.researchFocus,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.primaryText(isDark)
                                        .withAlpha(220),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 4),
                              Text(
                                mentorSummary(user),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 76),
            ],
          ),
        ),
      ),
    );
  }
}
