import 'package:flutter/material.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../state/app_state.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _focusController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    final user = AppStateScope.of(context).userState.currentUser;
    _nameController = TextEditingController(text: user.displayName);
    _focusController = TextEditingController(text: user.researchFocus);
    _initialized = true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _focusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final user = appState.userState.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo Profile Settings'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(compact: true),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 640,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Display Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _focusController,
                  maxLines: 2,
                  decoration:
                      const InputDecoration(labelText: 'Research Focus'),
                ),
                const SizedBox(height: 12),
                Text(
                  'Academic Rank: ${user.academicRank.label}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    appState.userState.updateCurrentUserProfile(
                      displayName: _nameController.text.trim(),
                      researchFocus: _focusController.text.trim(),
                    );
                    Navigator.of(context).pop();
                  },
                  child: const Text('Save Local Demo Profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
