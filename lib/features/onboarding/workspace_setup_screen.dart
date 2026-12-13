import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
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
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: const Text('Restore Workspace JSON'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: SizedBox(
            width: double.maxFinite,
            child: TextField(
              controller: jsonController,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Backup JSON',
                hintText: 'Paste exported workspace JSON backup...',
                alignLabelWithHint: true,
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
    jsonController.dispose();
  }

  Widget _buildOverviewPanel(ThemeData theme, {required bool isWide}) {
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 22),
      decoration: BoxDecoration(
        gradient: AppColors.azureHeroGradient(isDark: isDark),
        borderRadius: BorderRadius.circular(24),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppColors.tealDeep.withAlpha(46),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(28),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.water_drop_outlined,
                  color: AppColors.amberAccent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WTMG',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                    Text(
                      'Academic Research Workspace',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Set Up Your Workspace',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coordinate research tasks, laboratory milestones, and peer reviews with clear academic hierarchy and privacy controls.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withAlpha(230),
              height: 1.5,
            ),
          ),
          if (isWide) ...[
            const SizedBox(height: 22),
            Container(height: 1, color: Colors.white.withAlpha(45)),
            const SizedBox(height: 18),
            const _SetupHighlight(
              icon: Icons.visibility_outlined,
              title: 'Personal & Work Visibility',
              subtitle:
                  'Keep personal lists private while sharing group work lists by academic rank.',
            ),
            const SizedBox(height: 14),
            const _SetupHighlight(
              icon: Icons.rate_review_outlined,
              title: 'Structured Peer Reviews',
              subtitle:
                  'Track assignees, collaborators, reviewers, and approvals in one view.',
            ),
            const SizedBox(height: 14),
            const _SetupHighlight(
              icon: Icons.import_export_rounded,
              title: 'Portable JSON Backups',
              subtitle:
                  'Export and restore your entire research workspace anytime.',
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSetupForm(ThemeData theme) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 22,
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Researcher Profile',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Primary workspace owner details.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'e.g. Dr. Aditi Rao',
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter your full name'
                : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Institutional Email',
              hintText: 'name@university.edu',
            ),
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Enter your institutional email'
                : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<AcademicRank>(
            initialValue: _rank,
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
              if (r != null) setState(() => _rank = r);
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _focusController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Research Focus',
              hintText: 'e.g. Catchment hydrology & sediment modeling',
            ),
          ),
          const SizedBox(height: 26),
          Text(
            'Research Group Details (Optional)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _groupNameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Group / Lab Name',
              hintText: 'e.g. Catchment Hydrology Lab',
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final instField = TextFormField(
                controller: _institutionController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Institution',
                  hintText: 'University',
                ),
              );
              final deptField = TextFormField(
                controller: _departmentController,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Department',
                  hintText: 'Civil Eng.',
                ),
              );

              if (constraints.maxWidth < 320) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    instField,
                    const SizedBox(height: 16),
                    deptField,
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(child: instField),
                  const SizedBox(width: 16),
                  Expanded(child: deptField),
                ],
              );
            },
          ),
          const SizedBox(height: 26),
          FilledButton(
            onPressed: _submit,
            child: const Text('Create Workspace'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: _openRestoreDialog,
            icon: const Icon(Icons.upload_file_outlined, size: 18),
            label: const Text('Restore from JSON Backup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 780;
            return SingleChildScrollView(
              child: ContentWidth(
                maxWidth: isWide ? 1040 : 620,
                padding: EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 16,
                  vertical: isWide ? 28 : 16,
                ),
                child: Form(
                  key: _formKey,
                  child: isWide
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _buildOverviewPanel(theme, isWide: true),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              flex: 7,
                              child: _buildSetupForm(theme),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _buildOverviewPanel(theme, isWide: false),
                            const SizedBox(height: 16),
                            _buildSetupForm(theme),
                            const SizedBox(height: 24),
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SetupHighlight extends StatelessWidget {
  const _SetupHighlight({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(32),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white.withAlpha(215),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
