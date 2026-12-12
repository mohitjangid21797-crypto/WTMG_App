import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';

class GroupDetailsScreen extends StatefulWidget {
  const GroupDetailsScreen({super.key});

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _instController;
  late final TextEditingController _policyController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final details = AppStateScope.of(context).userState.groupDetails;
    _nameController = TextEditingController(text: details.groupName);
    _instController = TextEditingController(text: details.institution);
    _policyController = TextEditingController(text: details.policySummary);
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _instController.dispose();
    _policyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final details = appState.userState.groupDetails;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Details (Demo)'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 720,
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
                  controller: _instController,
                  decoration: const InputDecoration(labelText: 'Institution'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _policyController,
                  maxLines: 3,
                  decoration:
                      const InputDecoration(labelText: 'Visibility Policy'),
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Default senior visibility on work lists'),
                  value: details.seniorVisibilityDefault,
                  onChanged: (v) => appState.userState.updateGroupDetails(
                    details.copyWith(seniorVisibilityDefault: v),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Require Owner approval for new members'),
                  value: details.requireApprovalForNewMembers,
                  onChanged: (v) => appState.userState.updateGroupDetails(
                    details.copyWith(requireApprovalForNewMembers: v),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    appState.userState.updateGroupDetails(
                      details.copyWith(
                        groupName: _nameController.text.trim(),
                        institution: _instController.text.trim(),
                        policySummary: _policyController.text.trim(),
                      ),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Updated local demo group details.'),
                      ),
                    );
                  },
                  child: const Text('Save Demo Group Policy'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
