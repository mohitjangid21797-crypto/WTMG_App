import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/academic_rank.dart';
import '../../data/services/apps_script_auth_service.dart';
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
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  AcademicRank _selectedRank = AcademicRank.mtech;
  bool _obscurePassword = true;
  String? _errorText;
  String? _infoText;
  bool _submitting = false;
  bool _googleSubmitting = false;

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit(AppState appState) async {
    if (!appState.hasEmailPasswordServerConfigured) {
      setState(() {
        _infoText = null;
        _errorText =
            'Email/password sign-up requires WTMG_SERVER_URL. You can request access using Google Apps Script by tapping Continue with Google below.';
      });
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _errorText = null;
      _infoText = null;
      _submitting = true;
    });

    final res = await appState.registerAccount(
      displayName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      requestedAcademicRank: _selectedRank,
      mobileNumber: _mobileController.text.trim(),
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

  Future<void> _handleGoogleSignUp(AppState appState) async {
    if (_submitting || _googleSubmitting) return;
    final mobile = _mobileController.text.trim();
    if (mobile.isNotEmpty) {
      final digits = mobile.replaceAll(RegExp(r'\D'), '');
      if (!RegExp(r'^[+\d\s\-()]{7,24}$').hasMatch(mobile) ||
          digits.length < 7 ||
          digits.length > 15) {
        setState(() {
          _errorText = 'Enter a valid mobile number (7-15 digits).';
          _infoText = null;
        });
        return;
      }
    }
    setState(() {
      _errorText = null;
      _infoText = null;
      _googleSubmitting = true;
    });
    final res = await appState.signInWithGoogleAppsScript(
      requestedRole: _selectedRank,
      mobileNumber: mobile,
      note: _noteController.text.trim(),
    );
    if (!mounted) return;
    setState(() => _googleSubmitting = false);
    switch (res.status) {
      case GoogleAuthStatus.approved:
      case GoogleAuthStatus.pending:
      case GoogleAuthStatus.rejected:
        final isRootShell =
            ModalRoute.of(context)?.settings.name == RouteNames.home;
        if (!isRootShell) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil(RouteNames.home, (route) => false);
        }
        return;
      case GoogleAuthStatus.cancelled:
        setState(() {
          _errorText = null;
          _infoText = res.message;
        });
        return;
      case GoogleAuthStatus.roleRequired:
        if (res.email.isNotEmpty) {
          _emailController.text = res.email;
        }
        if (res.displayName.isNotEmpty &&
            _nameController.text.trim().isEmpty) {
          _nameController.text = res.displayName;
        }
        setState(() {
          _infoText = null;
          _errorText = res.message;
        });
        return;
      case GoogleAuthStatus.configurationError:
      case GoogleAuthStatus.networkError:
      case GoogleAuthStatus.platformUnsupported:
      case GoogleAuthStatus.error:
        setState(() {
          _infoText = null;
          _errorText = res.message;
        });
        return;
    }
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
                    'Create Account Request',
                    style: theme.textTheme.titleLarge,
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
                    validator: (v) {
                      final trimmed = (v ?? '').trim();
                      if (!_emailRegex.hasMatch(trimmed)) {
                        return 'Please enter a valid email address';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _mobileController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Mobile Number (Optional)',
                      hintText: '+91 98765 43210',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) {
                      final trimmed = (v ?? '').trim();
                      if (trimmed.isEmpty) return null;
                      if (!RegExp(r'^[+\d\s\-()]{7,24}$').hasMatch(trimmed)) {
                        return 'Enter a valid mobile number';
                      }
                      final digits = trimmed.replaceAll(RegExp(r'\D'), '');
                      if (digits.length < 7 || digits.length > 15) {
                        return 'Include between 7 and 15 digits';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      helperText:
                          'Min 8 chars with uppercase, lowercase, and a number',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _obscurePassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    validator: (v) {
                      final value = v ?? '';
                      if (value.length < 8) {
                        return 'Use at least 8 characters';
                      }
                      if (!RegExp(r'[A-Z]').hasMatch(value) ||
                          !RegExp(r'[a-z]').hasMatch(value) ||
                          !RegExp(r'\d').hasMatch(value)) {
                        return 'Include uppercase, lowercase, and a number';
                      }
                      return null;
                    },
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
                  if (_infoText != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _infoText!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.success(isDark),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: (_submitting || _googleSubmitting)
                        ? null
                        : () => _submit(appState),
                    child: Text(
                      _submitting
                          ? 'Submitting Request...'
                          : 'Submit Registration',
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: (_submitting || _googleSubmitting)
                        ? null
                        : () => _handleGoogleSignUp(appState),
                    icon: _googleSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                            ),
                          )
                        : const Icon(Icons.account_circle_outlined),
                    label: Text(
                      _googleSubmitting
                          ? 'Verifying with Google...'
                          : 'Continue with Google',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: (_submitting || _googleSubmitting)
                        ? null
                        : () => Navigator.of(context)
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
