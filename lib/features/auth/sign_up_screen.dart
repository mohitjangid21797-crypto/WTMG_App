import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/academic_rank.dart';
import '../../state/app_state.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  AcademicRank _selectedRank = AcademicRank.mtech;
  String? _requestedSupervisorId;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit(AppState appState) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    appState.userState.submitApprovalRequest(
      displayName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      requestedRank: _selectedRank,
      requestedSupervisorId: _requestedSupervisorId ?? '',
      note: _noteController.text.trim(),
    );
    Navigator.of(context).pushReplacementNamed(RouteNames.authPendingApproval);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Group Access'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 520,
          child: Form(
            key: _formKey,
            child: AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Request Research Group Access',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    AppStrings.authDemoNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'e.g., Dr. Elena Alvarez',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Institutional Email',
                      hintText: 'name@university.edu',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Please enter a valid email address'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<AcademicRank>(
                    initialValue: _selectedRank,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Academic Rank',
                    ),
                    items: AcademicRank.values
                        .map(
                          (rank) => DropdownMenuItem(
                            value: rank,
                            child: Text(
                              rank.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedRank = value);
                      }
                    },
                  ),
                  if (appState.userState.users.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      initialValue: _requestedSupervisorId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Requested Supervisor (Optional)',
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text(
                            'None selected',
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
                      onChanged: (value) =>
                          setState(() => _requestedSupervisorId = value),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Research Focus / Note (Optional)',
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => _submit(appState),
                    child: const Text('Submit Access Request'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context)
                        .pushReplacementNamed(RouteNames.authSignIn),
                    child: const Text('Back to Sign In'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
