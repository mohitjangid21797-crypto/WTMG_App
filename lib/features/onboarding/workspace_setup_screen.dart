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
  final _formSectionKey = GlobalKey();
  final _nameFocusNode = FocusNode();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _focusController = TextEditingController();
  final _groupNameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _departmentController = TextEditingController();
  AcademicRank _rank = AcademicRank.professor;

  @override
  void dispose() {
    _nameFocusNode.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _focusController.dispose();
    _groupNameController.dispose();
    _institutionController.dispose();
    _departmentController.dispose();
    super.dispose();
  }

  void _scrollToForm() {
    final targetContext = _formSectionKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
    _nameFocusNode.requestFocus();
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
      decoration: BoxDecoration(
        gradient: AppColors.azureHeroGradient(isDark: isDark),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.royalBlue.withAlpha(isDark ? 65 : 52),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: isWide ? 200 : 168,
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _WtmgResearchHeroPainter(isDark: isDark),
                  ),
                ),
                Positioned(
                  top: 18,
                  left: 20,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.workspaces_rounded,
                          color: AppColors.royalBlue,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WTMG',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                          Text(
                            'Research Group Workspace',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withAlpha(220),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              isWide ? 28 : 22,
              14,
              isWide ? 28 : 22,
              isWide ? 28 : 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set Up Your Workspace',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Coordinate research tasks, laboratory milestones, and peer reviews with clear academic hierarchy and privacy controls.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withAlpha(225),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _scrollToForm,
                    borderRadius: BorderRadius.circular(14),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 13,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Continue',
                            style: TextStyle(
                              color: AppColors.royalBlue,
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: AppColors.royalBlue,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (isWide) ...[
                  const SizedBox(height: 24),
                  Container(height: 1, color: Colors.white.withAlpha(42)),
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
          ),
        ],
      ),
    );
  }

  Widget _buildSetupForm(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    final blueAccent =
        isDark ? AppColors.royalBlueBright : AppColors.royalBlue;
    return AppCard(
      key: _formSectionKey,
      padding: const EdgeInsets.all(24),
      borderRadius: 20,
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkPeachCard : AppColors.iceBlueSoft,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  Icons.person_outline_rounded,
                  size: 19,
                  color: blueAccent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Researcher Profile',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Primary workspace owner details.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          TextFormField(
            controller: _nameController,
            focusNode: _nameFocusNode,
            textInputAction: TextInputAction.next,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'e.g. Dr. Aditi Rao',
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter your full name' : null,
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
          const SizedBox(height: 24),
          Text(
            'Research Group Details (Optional)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.charcoalInk,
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
                  color: Colors.white.withAlpha(210),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Crisp white-on-royal-blue blueprint grid & milestone orbital illustration.
class _WtmgResearchHeroPainter extends CustomPainter {
  const _WtmgResearchHeroPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final gridPaint = Paint()
      ..color = Colors.white.withAlpha(isDark ? 16 : 22)
      ..strokeWidth = 1;
    for (double x = 28; x < w; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 28; y < h; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    final centerGlow = Offset(w * 0.66, h * 0.44);
    canvas.drawCircle(
      centerGlow,
      h * 0.44,
      Paint()..color = Colors.white.withAlpha(24),
    );
    canvas.drawCircle(
      centerGlow,
      h * 0.28,
      Paint()..color = Colors.white.withAlpha(30),
    );

    final ringPaint = Paint()
      ..color = Colors.white.withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(centerGlow, h * 0.30, ringPaint);
    canvas.drawCircle(
      centerGlow,
      h * 0.18,
      Paint()
        ..color = Colors.white.withAlpha(140)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    final nodePositions = [
      Offset(centerGlow.dx - h * 0.30, centerGlow.dy),
      Offset(centerGlow.dx + h * 0.20, centerGlow.dy - h * 0.21),
      Offset(centerGlow.dx + h * 0.18, centerGlow.dy + h * 0.23),
    ];
    for (final pos in nodePositions) {
      canvas.drawCircle(
        pos,
        6,
        Paint()..color = Colors.white.withAlpha(80),
      );
      canvas.drawCircle(
        pos,
        3.2,
        Paint()..color = Colors.white,
      );
    }

    final emblemPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final checkWave = Path()
      ..moveTo(centerGlow.dx - 13, centerGlow.dy + 2)
      ..lineTo(centerGlow.dx - 3, centerGlow.dy + 11)
      ..lineTo(centerGlow.dx + 15, centerGlow.dy - 9);
    canvas.drawPath(checkWave, emblemPaint);

    final stepPath = Path()
      ..moveTo(0, h * 0.66)
      ..lineTo(w * 0.24, h * 0.66)
      ..lineTo(w * 0.24, h * 0.76)
      ..lineTo(w * 0.50, h * 0.76)
      ..lineTo(w * 0.50, h * 0.87)
      ..lineTo(w * 0.76, h * 0.87)
      ..lineTo(w * 0.76, h * 0.95)
      ..lineTo(w, h * 0.95);

    canvas.drawPath(
      stepPath,
      Paint()
        ..color = Colors.white.withAlpha(90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(covariant _WtmgResearchHeroPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
