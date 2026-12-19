import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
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
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  AcademicRank _selectedRank = AcademicRank.mtech;
  String? _errorText;
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppState appState) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _errorText = null;
      _submitting = true;
    });

    final res = await appState.registerAccount(
      displayName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      requestedAcademicRank: _selectedRank,
      note: _noteController.text,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!res.ok) {
      setState(() => _errorText = res.message);
      return;
    }

    _passwordController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
    Navigator.of(context).pushReplacementNamed(RouteNames.authConfirmEmail);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
                    'Server: ${appState.isServerConfigured ? appState.serverUrl : "Not configured"}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.mutedText(isDark),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.subtleSurface(isDark),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border(isDark)),
                    ),
                    child: Text(
                      'Selecting an academic role submits a request only. Your account remains inactive until you verify your email and a group Owner or Developer approves your role.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText(isDark),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      hintText: 'e.g., Priya Nair',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Please enter your full name'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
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
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Password (min 8 characters)',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (v) => (v == null || v.length < 8)
                        ? 'Use at least 8 characters'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<AcademicRank>(
                    initialValue: _selectedRank,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Requested Academic Role (Requires Approval)',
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
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Research Focus / Supervisor Note (Optional)',
                    ),
                  ),
                  if (_errorText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _errorText!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.danger(isDark),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _submitting ? null : () => _submit(appState),
                    child: Text(
                      _submitting
                          ? 'Submitting Request...'
                          : 'Submit Registration',
                    ),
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
