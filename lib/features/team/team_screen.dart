import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../data/models/academic_rank.dart';
import '../../data/models/admin_role.dart';
import '../../data/models/app_user.dart';
import '../../state/app_state.dart';

class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  Future<void> _showAddMemberDialog(
    BuildContext context,
    AppState appState,
  ) async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final focusController = TextEditingController();
    var rank = AcademicRank.phd;
    final selectedAdminRoles = <AdminRole>{};
    String? supervisorId;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: const Text('Add Team Member'),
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
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'e.g., Dr. Elena Alvarez',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email Address',
                        hintText: 'name@university.edu',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<AcademicRank>(
                      initialValue: rank,
                      isExpanded: true,
                      decoration:
                          const InputDecoration(labelText: 'Academic Rank'),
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
                        if (v != null) setDialogState(() => rank = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: focusController,
                      decoration: const InputDecoration(
                        labelText: 'Research Focus',
                        hintText: 'e.g., Sediment transport & field hydrology',
                      ),
                    ),
                    if (appState.userState.users.isNotEmpty) ...[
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
                          ...appState.userState.users.map(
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
                    const SizedBox(height: 12),
                    Text(
                      'Admin Roles',
                      style: Theme.of(ctx).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: AdminRole.values.map((role) {
                        final active = selectedAdminRoles.contains(role);
                        return FilterChip(
                          label: Text(role.label),
                          selected: active,
                          onSelected: (selected) {
                            setDialogState(() {
                              if (selected) {
                                selectedAdminRoles.add(role);
                              } else {
                                selectedAdminRoles.remove(role);
                              }
                            });
                          },
                        );
                      }).toList(),
                    ),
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
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Add Member'),
            ),
          ],
        ),
      ),
    );

    if (created == true && nameController.text.trim().isNotEmpty) {
      appState.userState.addMember(
        displayName: nameController.text.trim(),
        email: emailController.text.trim().isEmpty
            ? '${nameController.text.trim().toLowerCase().replaceAll(' ', '.')}@wtmg.org'
            : emailController.text.trim(),
        academicRank: rank,
        adminRoles: selectedAdminRoles.toList(),
        researchFocus: focusController.text.trim(),
        supervisorIds: supervisorId == null ? const [] : [supervisorId!],
      );
    }

    nameController.dispose();
    emailController.dispose();
    focusController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final users = appState.userState.users;
    final usersById = appState.userState.usersById;
    final currentUserId = appState.userState.currentUser.id;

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
        actions: [
          IconButton(
            tooltip: 'Add member',
            icon: const Icon(Icons.person_add_outlined),
            onPressed: () => _showAddMemberDialog(context, appState),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMemberDialog(context, appState),
        icon: const Icon(Icons.person_add_outlined),
        label: const Text('Add Member'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                backgroundColor: theme.brightness == Brightness.dark
                    ? AppColors.darkPeachCard
                    : AppColors.peachCard,
                borderColor: theme.brightness == Brightness.dark
                    ? AppColors.darkBorder
                    : AppColors.peachRingTint,
                showShadow: false,
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 18,
                      color: AppColors.amberDeep,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Academic ranks determine senior list visibility; admin roles grant workspace management permissions. Personal lists and restricted tasks stay hidden when viewing teammates.',
                        style: theme.textTheme.bodySmall,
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
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.amberAccent,
                              width: 1.8,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 22,
                            backgroundColor: user.avatarColor,
                            foregroundColor: Colors.white,
                            child: Text(
                              user.initials,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700),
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
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (users.length > 1 &&
                                      user.id != currentUserId)
                                    IconButton(
                                      tooltip: 'Remove member',
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.person_remove_outlined,
                                        size: 18,
                                      ),
                                      onPressed: () =>
                                          appState.userState.removeMember(user.id),
                                    ),
                                ],
                              ),
                              Text(
                                '$visibleAssignedCount visible ${visibleAssignedCount == 1 ? 'task' : 'tasks'}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  StatusChip(
                                    label: user.academicRank.label,
                                    color: user.academicRank.isSeniorRole
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.secondary,
                                  ),
                                  ...user.adminRoles.map(
                                    (role) => StatusChip(
                                      label: 'Admin: ${role.label}',
                                      color: theme.colorScheme.tertiary,
                                    ),
                                  ),
                                  if (menteeCount > 0)
                                    StatusChip(
                                      label: 'Supervises $menteeCount',
                                      color: AppColors.amberDeep,
                                      icon: Icons.supervisor_account_outlined,
                                    ),
                                ],
                              ),
                              if (user.researchFocus.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  user.researchFocus,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                mentorSummary(user),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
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
              const SizedBox(height: 16),
              const AppSectionHeader(
                title: 'Academic Rank Reference',
                subtitle: '7 supported ranks in WTMG',
              ),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < AcademicRank.values.length; i++) ...[
                      if (i > 0)
                        Divider(
                          height: 1,
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ListTile(
                        dense: true,
                        leading: CircleAvatar(
                          radius: 13,
                          backgroundColor: theme.colorScheme.surfaceContainerLow,
                          child: Text(
                            '${i + 1}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        title: Text(AcademicRank.values[i].label),
                        trailing: Text(
                          AcademicRank.values[i].isSeniorRole
                              ? 'Senior visibility tier'
                              : 'Standard tier',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AcademicRank.values[i].isSeniorRole
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 72),
            ],
          ),
        ),
      ),
    );
  }
}
