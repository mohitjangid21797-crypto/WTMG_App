import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/admin_role.dart';
import '../../state/app_state.dart';

class GroupDetailsScreen extends StatefulWidget {
  const GroupDetailsScreen({super.key});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
  late TextEditingController _nameController;
  late TextEditingController _institutionController;
  late TextEditingController _departmentController;
  late TextEditingController _policyController;
  late bool _seniorVisibilityDefault;
  late bool _requireApproval;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final details = AppStateScope.of(context).userState.groupDetails;
      _nameController = TextEditingController(text: details.groupName);
      _institutionController =
          TextEditingController(text: details.institution);
      _departmentController = TextEditingController(text: details.department);
      _policyController = TextEditingController(text: details.policySummary);
      _seniorVisibilityDefault = details.seniorVisibilityDefault;
      _requireApproval = details.requireApprovalForNewMembers;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _institutionController.dispose();
    _departmentController.dispose();
    _policyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final hasOwner = appState.userState.currentUser.hasAdminRole(AdminRole.owner);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Details'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!hasOwner)
                AppCard(
                  backgroundColor:
                      theme.colorScheme.tertiaryContainer.withAlpha(65),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Owner Admin Role Required (Simulated)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppStrings.simulatedRoleNotice,
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonal(
                        onPressed: () => appState.userState
                            .toggleCurrentUserAdminRole(AdminRole.owner),
                        child: const Text('Enable Simulated Owner Role'),
                      ),
                    ],
                  ),
                )
              else
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _nameController,
                        decoration:
                            const InputDecoration(labelText: 'Group Name'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _institutionController,
                        decoration:
                            const InputDecoration(labelText: 'Institution'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _departmentController,
                        decoration:
                            const InputDecoration(labelText: 'Department'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _policyController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Group Visibility Policy Summary',
                          alignLabelWithHint: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Enable senior visibility on new work lists by default',
                        ),
                        value: _seniorVisibilityDefault,
                        onChanged: (v) =>
                            setState(() => _seniorVisibilityDefault = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Require Owner approval for new member requests',
                        ),
                        value: _requireApproval,
                        onChanged: (v) => setState(() => _requireApproval = v),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () {
                          final current = appState.userState.groupDetails;
                          appState.userState.updateGroupDetails(
                            current.copyWith(
                              groupName: _nameController.text.trim(),
                              institution: _institutionController.text.trim(),
                              department: _departmentController.text.trim(),
                              policySummary: _policyController.text.trim(),
                              seniorVisibilityDefault: _seniorVisibilityDefault,
                              requireApprovalForNewMembers: _requireApproval,
                            ),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Saved group settings locally (Demo).',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: const Text('Save Group Settings'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
