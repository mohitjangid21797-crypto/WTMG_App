import 'dart:math' as math;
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
  final _serverFocusNode = FocusNode();
  final _serverController = TextEditingController();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _focusController = TextEditingController();
  final _groupNameController = TextEditingController();
  final _institutionController = TextEditingController();
  final _departmentController = TextEditingController();

  bool _useLocalOfflineMode = false;
  bool _submitting = false;
  AcademicRank _rank = AcademicRank.mtech;

  @override
  void dispose() {
    _serverFocusNode.dispose();
    _serverController.dispose();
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
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    }
    _serverFocusNode.requestFocus();
  }

  Future<void> _submitServerConnect() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final appState = AppStateScope.of(context);
    await appState.connectToServer(_serverController.text);
    if (mounted) setState(() => _submitting = false);
  }

  Future<void> _submitLocalOffline() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final appState = AppStateScope.of(context);
    await appState.createLocalOfflineWorkspace(
      displayName: _nameController.text,
      email: _emailController.text,
      academicRank: _rank,
      researchFocus: _focusController.text,
      groupName: _groupNameController.text,
      institution: _institutionController.text,
      department: _departmentController.text,
    );
    if (mounted) setState(() => _submitting = false);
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
    final ctaBg = AppColors.canalDark;
    final ctaInk = AppColors.darkCanvas;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? const LinearGradient(
                colors: [
                  Color(0xFF0E1E24),
                  Color(0xFF142D35),
                  Color(0xFF183942),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomRight,
              )
            : const LinearGradient(
                colors: [
                  Color(0xFF0A4D56),
                  Color(0xFF0C616B),
                  Color(0xFF117681),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.canalDark.withAlpha(isDark ? 65 : 90),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.canalDark.withAlpha(isDark ? 36 : 42),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: isWide ? 228 : 196,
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
                          color: ctaBg,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: ctaBg.withAlpha(90),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.workspaces_rounded,
                          color: ctaInk,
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
                              letterSpacing: 0.7,
                            ),
                          ),
                          Text(
                            'Research Group Workspace',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white.withAlpha(210),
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
              10,
              isWide ? 28 : 22,
              isWide ? 28 : 24,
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
                  'Connect once to your research group server or set up a persistent offline workspace. Your signed-in session stays saved across restarts.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withAlpha(210),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 20),
                Material(
                  color: ctaBg,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: _scrollToForm,
                    borderRadius: BorderRadius.circular(14),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 22,
                        vertical: 13,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Continue',
                            style: TextStyle(
                              color: ctaInk,
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            Icons.arrow_forward_rounded,
                            color: ctaInk,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (isWide) ...[
                  const SizedBox(height: 24),
                  Container(height: 1, color: Colors.white.withAlpha(38)),
                  const SizedBox(height: 18),
                  const _SetupHighlight(
                    icon: Icons.verified_user_outlined,
                    title: 'Persistent Verified Sessions',
                    subtitle:
                        'Tokens stay in secure device storage so you reopen directly into your workspace.',
                  ),
                  const SizedBox(height: 14),
                  const _SetupHighlight(
                    icon: Icons.how_to_reg_outlined,
                    title: 'Approval & Server Roles',
                    subtitle:
                        'Owner, Developer, and Category Admin privileges are verified strictly by the server.',
                  ),
                  const SizedBox(height: 14),
                  const _SetupHighlight(
                    icon: Icons.cloud_off_rounded,
                    title: 'Offline Cached Resilience',
                    subtitle:
                        'View your permitted cached workspace when the server is temporarily unreachable.',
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
    final accent = AppColors.accent(isDark);

    return AppCard(
      key: _formSectionKey,
      padding: const EdgeInsets.all(24),
      borderRadius: 20,
      showShadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.subtleSurface(isDark),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border(isDark)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _ModeTab(
                    label: 'Connect to Server',
                    selected: !_useLocalOfflineMode,
                    onTap: () => setState(() => _useLocalOfflineMode = false),
                  ),
                ),
                Expanded(
                  child: _ModeTab(
                    label: 'Local Offline',
                    selected: _useLocalOfflineMode,
                    onTap: () => setState(() => _useLocalOfflineMode = true),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (!_useLocalOfflineMode) ...[
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.subtleSurface(isDark),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(Icons.dns_outlined, size: 19, color: accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Research Group Server',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Save your group backend endpoint to sign in or request membership.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextFormField(
              controller: _serverController,
              focusNode: _serverFocusNode,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Server URL',
                hintText: 'https://wtmg.example.edu or http://10.0.2.2:4000',
                prefixIcon: Icon(Icons.link_rounded),
              ),
              validator: (v) {
                if (_useLocalOfflineMode) return null;
                final text = (v ?? '').trim();
                if (text.isEmpty) return 'Enter your workspace server URL';
                final uri = Uri.tryParse(text);
                if (uri == null || !uri.hasScheme || !uri.hasAuthority) {
                  return 'Enter a valid http:// or https:// server address';
                }
                return null;
              },
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _submitting ? null : _submitServerConnect,
              icon: const Icon(Icons.login_rounded),
              label: const Text('Connect to Workspace Server'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _openRestoreDialog,
              icon: const Icon(Icons.upload_file_outlined, size: 18),
              label: const Text('Restore from JSON Backup'),
            ),
          ] else ...[
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.subtleSurface(isDark),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    size: 19,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Local Offline Workspace',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        'Stored on this device only. Admin group roles require a verified server connection.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText(isDark),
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
              textInputAction: TextInputAction.next,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              decoration: const InputDecoration(
                labelText: 'Full Name',
                hintText: 'e.g. Dr. Aditi Rao',
              ),
              validator: (v) {
                if (!_useLocalOfflineMode) return null;
                return (v == null || v.trim().isEmpty)
                    ? 'Enter your full name'
                    : null;
              },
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
              validator: (v) {
                if (!_useLocalOfflineMode) return null;
                return (v == null || v.trim().isEmpty)
                    ? 'Enter your institutional email'
                    : null;
              },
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
                color: AppColors.primaryText(isDark),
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
              onPressed: _submitting ? null : _submitLocalOffline,
              child: const Text('Create Workspace'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _openRestoreDialog,
              icon: const Icon(Icons.upload_file_outlined, size: 18),
              label: const Text('Restore from JSON Backup'),
            ),
          ],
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

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: selected ? AppColors.accent(isDark) : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected
                  ? AppColors.onAccent(isDark)
                  : AppColors.mutedText(isDark),
              fontWeight: FontWeight.w700,
            ),
          ),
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
            color: AppColors.canalDark.withAlpha(42),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.canalDark.withAlpha(80)),
          ),
          child: Icon(icon, size: 18, color: AppColors.canalDark),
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
                  color: Colors.white.withAlpha(205),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WtmgResearchHeroPainter extends CustomPainter {
  const _WtmgResearchHeroPainter({required this.isDark});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cyan = AppColors.canalDark;
    const paleCyan = Color(0xFFA6E5EC);

    final gridPaint = Paint()
      ..color = cyan.withAlpha(isDark ? 18 : 22)
      ..strokeWidth = 1;
    for (double x = 28; x < w; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, h), gridPaint);
    }
    for (double y = 28; y < h; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(w, y), gridPaint);
    }

    final center = Offset(w * 0.68, h * 0.43);
    final radius = math.min(w, h) * 0.29;

    canvas.drawCircle(
      center,
      radius * 1.48,
      Paint()..color = cyan.withAlpha(24),
    );
    canvas.drawCircle(
      center,
      radius * 1.14,
      Paint()..color = cyan.withAlpha(32),
    );

    final bellPaint = Paint()
      ..color = cyan.withAlpha(170)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(center.dx - radius * 0.82, center.dy - radius * 0.82),
        radius: radius * 0.28,
      ),
      math.pi * 0.9,
      math.pi * 0.9,
      false,
      bellPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(center.dx + radius * 0.82, center.dy - radius * 0.82),
        radius: radius * 0.28,
      ),
      math.pi * 1.2,
      math.pi * 0.9,
      false,
      bellPaint,
    );

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = const Color(0xFF0F262D)
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = cyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2,
    );
    canvas.drawCircle(
      center,
      radius * 0.82,
      Paint()
        ..color = paleCyan.withAlpha(90)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    final tickPaint = Paint()
      ..color = paleCyan.withAlpha(180)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12 - math.pi / 2;
      final outer = Offset(
        center.dx + math.cos(angle) * radius * 0.74,
        center.dy + math.sin(angle) * radius * 0.74,
      );
      final inner = Offset(
        center.dx + math.cos(angle) * radius * 0.62,
        center.dy + math.sin(angle) * radius * 0.62,
      );
      canvas.drawLine(inner, outer, tickPaint);
    }

    final handPaint = Paint()
      ..color = paleCyan
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      center,
      Offset(center.dx - radius * 0.34, center.dy - radius * 0.22),
      handPaint,
    );
    canvas.drawLine(
      center,
      Offset(center.dx + radius * 0.46, center.dy - radius * 0.34),
      Paint()
        ..color = cyan
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 4, Paint()..color = paleCyan);

    final nodePositions = [
      Offset(center.dx - radius * 1.15, center.dy + radius * 0.2),
      Offset(center.dx + radius * 1.08, center.dy + radius * 0.38),
    ];
    for (final pos in nodePositions) {
      canvas.drawCircle(pos, 5.5, Paint()..color = cyan.withAlpha(80));
      canvas.drawCircle(pos, 3.0, Paint()..color = paleCyan);
    }

    final stepPath = Path()
      ..moveTo(0, h * 0.68)
      ..lineTo(w * 0.24, h * 0.68)
      ..lineTo(w * 0.24, h * 0.79)
      ..lineTo(w * 0.50, h * 0.79)
      ..lineTo(w * 0.50, h * 0.89)
      ..lineTo(w * 0.76, h * 0.89)
      ..lineTo(w * 0.76, h * 0.96)
      ..lineTo(w, h * 0.96);

    canvas.drawPath(
      stepPath,
      Paint()
        ..color = cyan.withAlpha(170)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.9
        ..strokeJoin = StrokeJoin.miter,
    );
  }

  @override
  bool shouldRepaint(covariant _WtmgResearchHeroPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
