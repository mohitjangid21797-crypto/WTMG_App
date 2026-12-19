import 'package:material_ui/material_ui.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../state/app_state.dart';
import 'widgets/admin_access_denied.dart';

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
  bool _saving = false;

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

    if (!appState.canEditGroupPolicy) {
      return Scaffold(
        appBar: AppBar(title: const Text('Group Details')),
        body: const AdminAccessDenied(
          requiredRole: 'Verified Owner',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Details'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Group Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _institutionController,
                  decoration: const InputDecoration(labelText: 'Institution'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _departmentController,
                  decoration: const InputDecoration(labelText: 'Department'),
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
                    'Require Owner/Developer approval for new member requests',
                  ),
                  value: _requireApproval,
                  onChanged: (v) => setState(() => _requireApproval = v),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _saving
                      ? null
                      : () async {
                          setState(() => _saving = true);
                          final current = appState.userState.groupDetails;
                          final res = await appState.saveGroupDetails(
                            current.copyWith(
                              groupName: _nameController.text.trim(),
                              institution: _institutionController.text.trim(),
                              department: _departmentController.text.trim(),
                              policySummary: _policyController.text.trim(),
                              seniorVisibilityDefault: _seniorVisibilityDefault,
                              requireApprovalForNewMembers: _requireApproval,
                            ),
                          );
                          if (!context.mounted) return;
                          setState(() => _saving = false);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(res.message)),
                          );
                        },
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(_saving ? 'Saving...' : 'Save Group Settings'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
