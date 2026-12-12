import 'package:material_ui/material_ui.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/academic_rank.dart';
import '../../state/app_state.dart';

class WorkspaceSetupScreen extends StatefulWidget {
  const WorkspaceSetupScreen({super.key});

  @override
  State<WorkspaceSetupScreen> createState() => _WorkspaceSetupScreenState();
}

class _WorkspaceSetupScreenState extends State<WorkspaceSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _focusController = TextEditingController();
  final _groupNameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _departmentController = TextEditingController();
  AcademicRank _rank = AcademicRank.professor;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _focusController.dispose();
    _groupNameController.dispose();
    _institutionController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final appState = AppStateScope.of(context);
    appState.userState.initializeWorkspace(
      displayName: _nameController.text,
      email: _emailController.text,
      academicRank: _rank,
      researchFocus: _focusController.text,
      groupName: _groupNameController.text,
      institution: _institutionController.text,
      department: _departmentController.text,
    );
  }

  Future<void> _openRestoreDialog() async {
    final appState = AppStateScope.of(context);
    final jsonController = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Restore Workspace JSON'),
        content: TextField(
          controller: jsonController,
          maxLines: 6,
          decoration: const InputDecoration(
            hintText: 'Paste exported workspace JSON backup...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final ok = appState.importWorkspaceJson(jsonController.text);
              Navigator.of(dialogContext).pop();
              messenger.showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Workspace restored from backup.'
                        : 'Invalid or empty workspace JSON backup.',
                  ),
                ),
              );
            },
            child: const Text('Restore'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('WTMG Setup')),
      body: SingleChildScrollView(
        child: ContentWidth(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.workspaces_rounded,
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Set up your WTMG workspace',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Create your primary research profile and group workspace to start adding projects, lists, tasks, and team members.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Primary Profile (Owner)',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name *',
                          hintText: 'e.g. Dr. Aditi Rao',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Academic Email *',
                          hintText: 'name@university.edu',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter your academic email'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<AcademicRank>(
                        initialValue: _rank,
                        decoration: const InputDecoration(
                          labelText: 'Academic Rank',
                        ),
                        items: AcademicRank.values
                            .map(
                              (r) => DropdownMenuItem(
                                value: r,
                                child: Text(r.label),
                              ),
                            )
                            .toList(),
                        onChanged: (r) {
                          if (r != null) setState(() => _rank = r);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _focusController,
                        decoration: const InputDecoration(
                          labelText: 'Research Focus',
                          hintText: 'Primary research topic or specialization',
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Research Group Details',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _groupNameController,
                        decoration: const InputDecoration(
                          labelText: 'Group / Lab Name',
                          hintText: 'e.g. Catchment Hydrology Lab',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _institutionController,
                        decoration: const InputDecoration(
                          labelText: 'Institution',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _departmentController,
                        decoration: const InputDecoration(
                          labelText: 'Department',
                        ),
                      ),
                      const SizedBox(height: 18),
                      FilledButton.icon(
                        onPressed: _submit,
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Create Workspace'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _openRestoreDialog,
                  icon: const Icon(Icons.upload_file_outlined),
                  label: const Text('Restore from JSON Backup'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
