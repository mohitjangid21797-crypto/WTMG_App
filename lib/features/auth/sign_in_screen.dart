import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/academic_rank.dart';
import '../../data/models/account_status.dart';
import '../../data/services/apps_script_auth_service.dart';
import '../../state/app_state.dart';

/// Modern Login / Sign Up entry screen replacing the legacy Setup Workspace view.
/// Reuses [AcademicRank.values] directly for role selection and delegates
/// authentication and approval requests to the existing WTMG backend.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  AcademicRank? _selectedRank;
  bool _isSignUpMode = false;
  bool _obscurePassword = true;
  bool _submitting = false;
  bool _googleSubmitting = false;
  bool _initialized = false;
  String? _errorText;
  String? _infoText;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      if (appState.pendingEmail != null && appState.pendingEmail!.isNotEmpty) {
        _emailController.text = appState.pendingEmail!;
      } else if (appState.userState.hasUsers) {
        _emailController.text = appState.userState.currentUser.emailPlaceholder;
      }
      _selectedRank = appState.pendingRequestedRank;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String? _validateMobile(String? raw) {
    if (!_isSignUpMode) return null;
    final value = (raw ?? '').trim();
    if (value.isEmpty) return null;
    if (!RegExp(r'^[+\d\s\-()]{7,24}$').hasMatch(value)) {
      return 'Enter a valid mobile number.';
    }
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Include between 7 and 15 digits.';
    }
    return null;
  }

  String? _validateEmail(String? raw) {
    final value = (raw ?? '').trim();
    if (value.isEmpty) return 'Enter your email address.';
    if (!_emailRegex.hasMatch(value)) return 'Enter a valid email address.';
    return null;
  }

  String? _validatePassword(String? raw) {
    final value = raw ?? '';
    if (value.isEmpty) return 'Enter your password.';
    if (_isSignUpMode) {
      if (value.length < 8) return 'Password must be at least 8 characters.';
      if (!RegExp(r'[A-Z]').hasMatch(value)) {
        return 'Include at least one uppercase letter.';
      }
      if (!RegExp(r'[a-z]').hasMatch(value)) {
        return 'Include at least one lowercase letter.';
      }
      if (!RegExp(r'\d').hasMatch(value)) {
        return 'Include at least one number.';
      }
    }
    return null;
  }

  Future<void> _handleLogin(AppState appState) async {
    if (_isSignUpMode) {
      setState(() {
        _isSignUpMode = false;
        _errorText = null;
        _infoText = null;
      });
      return;
    }

    if (!appState.hasEmailPasswordServerConfigured) {
      setState(() {
        _infoText = null;
        _errorText =
            'Email/password login requires WTMG_SERVER_URL. You can test Google sign-in right away with Continue with Google below.';
      });
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedRank == null) {
      setState(() => _errorText = 'Please select your role.');
      return;
    }

    setState(() {
      _errorText = null;
      _infoText = null;
      _submitting = true;
    });

    final result = await appState.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
      expectedRole: _selectedRank,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (result.ok) {
      _passwordController.clear();
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      return;
    }

    if (result.nextState == AccountState.emailUnverified) {
      Navigator.of(context).pushReplacementNamed(RouteNames.authConfirmEmail);
      return;
    }
    if (result.nextState == AccountState.approvalPending) {
      Navigator.of(context).pushReplacementNamed(RouteNames.authPendingApproval);
      return;
    }

    setState(() => _errorText = result.errorMessage ?? 'Unable to sign in.');
  }

  Future<void> _handleSignUp(AppState appState) async {
    if (!_isSignUpMode) {
      setState(() {
        _isSignUpMode = true;
        _errorText = null;
        _infoText = null;
      });
      return;
    }

    if (!appState.hasEmailPasswordServerConfigured) {
      setState(() {
        _infoText = null;
        _errorText =
            'Email/password sign-up requires WTMG_SERVER_URL. To request access through Google Apps Script, choose your role and tap Continue with Google below.';
      });
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_selectedRank == null) {
      setState(() => _errorText = 'Please select your role.');
      return;
    }

    final email = _emailController.text.trim().toLowerCase();
    final derivedName = _nameController.text.trim().isNotEmpty
        ? _nameController.text.trim()
        : email.split('@').first.replaceAll(RegExp(r'[._\-]+'), ' ');

    setState(() {
      _errorText = null;
      _infoText = null;
      _submitting = true;
    });

    final result = await appState.registerAccount(
      displayName: derivedName,
      email: email,
      password: _passwordController.text,
      requestedAcademicRank: _selectedRank!,
      mobileNumber: _mobileController.text.trim(),
      note: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    if (!result.ok) {
      setState(() => _errorText = result.message);
      return;
    }

    _passwordController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message)),
    );
    Navigator.of(context).pushReplacementNamed(RouteNames.authConfirmEmail);
  }

  Future<void> _handleGoogleSignIn(AppState appState) async {
    if (_submitting || _googleSubmitting) return;

    if (_isSignUpMode && _selectedRank == null) {
      setState(() {
        _errorText =
            'Please select your academic role before submitting your Google sign-up request.';
        _infoText = null;
      });
      return;
    }

    final mobileErr = _isSignUpMode ? _validateMobile(_mobileController.text) : null;
    if (mobileErr != null) {
      setState(() {
        _errorText = mobileErr;
        _infoText = null;
      });
      return;
    }

    setState(() {
      _errorText = null;
      _infoText = null;
      _googleSubmitting = true;
    });

    final result = await appState.signInWithGoogleAppsScript(
      requestedRole: _selectedRank,
      mobileNumber: _mobileController.text.trim(),
      note: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _googleSubmitting = false);

    switch (result.status) {
      case GoogleAuthStatus.approved:
      case GoogleAuthStatus.pending:
      case GoogleAuthStatus.rejected:
        _passwordController.clear();
        // If SignInScreen is hosted inside AppShell's root route, AppShell
        // rebuilds automatically to Dashboard / PendingApprovalScreen /
        // _BlockedAccountView. Otherwise return to the root shell cleanly so
        // AppShell is never replaced or bypassed.
        final isRootShell =
            ModalRoute.of(context)?.settings.name == RouteNames.home;
        if (!isRootShell) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil(RouteNames.home, (route) => false);
        }
        return;
      case GoogleAuthStatus.roleRequired:
        if (result.email.isNotEmpty) {
          _emailController.text = result.email;
        }
        if (result.displayName.isNotEmpty &&
            _nameController.text.trim().isEmpty) {
          _nameController.text = result.displayName;
        }
        setState(() {
          _isSignUpMode = true;
          _infoText = null;
          _errorText = result.message;
        });
        return;
      case GoogleAuthStatus.cancelled:
        setState(() {
          _errorText = null;
          _infoText = result.message;
        });
        return;
      case GoogleAuthStatus.configurationError:
      case GoogleAuthStatus.networkError:
      case GoogleAuthStatus.platformUnsupported:
      case GoogleAuthStatus.error:
        setState(() {
          _infoText = null;
          _errorText = result.message;
        });
        return;
    }
  }

  void _handleEnterDemo(AppState appState) {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final role = _selectedRank;

    _passwordController.clear();
    setState(() {
      _errorText = null;
      _infoText = null;
    });

    appState.enterDemoDashboard(
      displayName: name.isEmpty ? null : name,
      email: email.isEmpty ? null : email,
      academicRank: role,
    );

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isExpired = appState.accountState == AccountState.sessionExpired;
    final accent = AppColors.accent(isDark);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              vertical: MediaQuery.sizeOf(context).width < 400 ? 16 : 28,
            ),
            child: ContentWidth(
              maxWidth: 440,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Editorial brand lockup
                  Column(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.workspaces_rounded,
                          color: AppColors.onAccent(isDark),
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'WTMG Workspace',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _isSignUpMode
                            ? 'Request access with administrator approval'
                            : 'Sign in with your approved workspace account',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.mutedText(isDark),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  if (isExpired) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.warning(isDark)
                            .withAlpha(isDark ? 32 : 18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 18,
                            color: AppColors.warning(isDark),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              appState.statusMessage ??
                                  'Your session expired. Log in again to continue.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.warning(isDark),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  AppCard(
                    padding: EdgeInsets.all(
                      MediaQuery.sizeOf(context).width < 400 ? 18 : 24,
                    ),
                    showShadow: true,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Segmented Login / Sign Up switcher
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.subtleSurface(isDark),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.border(isDark),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _AuthModeTab(
                                    label: 'Login',
                                    selected: !_isSignUpMode,
                                    onTap: (_submitting || _googleSubmitting)
                                        ? null
                                        : () => setState(() {
                                              _isSignUpMode = false;
                                              _errorText = null;
                                              _infoText = null;
                                            }),
                                  ),
                                ),
                                Expanded(
                                  child: _AuthModeTab(
                                    label: 'Sign Up',
                                    selected: _isSignUpMode,
                                    onTap: (_submitting || _googleSubmitting)
                                        ? null
                                        : () => setState(() {
                                              _isSignUpMode = true;
                                              _errorText = null;
                                              _infoText = null;
                                            }),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (_isSignUpMode) ...[
                            TextFormField(
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                hintText: 'Enter your full name',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) {
                                if (!_isSignUpMode) return null;
                                if (v == null || v.trim().isEmpty) {
                                  return 'Enter your full name.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            decoration: const InputDecoration(
                              labelText: 'Email Address',
                              hintText: 'name@university.edu',
                              prefixIcon: Icon(Icons.email_outlined),
                            ),
                            validator: _validateEmail,
                          ),
                          if (_isSignUpMode) ...[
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
                              validator: _validateMobile,
                            ),
                          ],
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.next,
                            decoration: InputDecoration(
                              labelText: 'Password',
                              helperText: _isSignUpMode
                                  ? 'Min 8 chars with uppercase, lowercase, and a number'
                                  : null,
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
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<AcademicRank>(
                            initialValue: _selectedRank,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Role',
                              prefixIcon: Icon(Icons.badge_outlined),
                            ),
                            hint: const Text('Select your role'),
                            items: AcademicRank.values
                                .map(
                                  (rank) => DropdownMenuItem<AcademicRank>(
                                    value: rank,
                                    child: Text(
                                      rank.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (_submitting || _googleSubmitting)
                                ? null
                                : (value) =>
                                    setState(() => _selectedRank = value),
                            validator: (value) => value == null
                                ? 'Please select your role.'
                                : null,
                          ),
                          if (_isSignUpMode) ...[
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _noteController,
                              maxLines: 2,
                              textInputAction: TextInputAction.done,
                              decoration: const InputDecoration(
                                labelText: 'Research Focus / Note (Optional)',
                                hintText: 'Brief research area or supervisor context',
                                prefixIcon: Icon(Icons.notes_outlined),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.subtleSurface(isDark),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 17,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      appState.hasEmailPasswordServerConfigured
                                          ? 'New requests stay PENDING until an assigned approver confirms access. Google sign-up uses Apps Script directly; email/password sign-up uses WTMG_SERVER_URL.'
                                          : 'Select your role and tap Continue with Google to request access via Apps Script approval (no WTMG email/password server required).',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.mutedText(isDark),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_errorText != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.danger(isDark)
                                    .withAlpha(isDark ? 32 : 16),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.error_outline_rounded,
                                    size: 17,
                                    color: AppColors.danger(isDark),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorText!,
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color: AppColors.danger(isDark),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_infoText != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _infoText!,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.success(isDark),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                          const SizedBox(height: 18),
                          if (!_isSignUpMode) ...[
                            FilledButton.icon(
                              onPressed: (_submitting || _googleSubmitting)
                                  ? null
                                  : () => _handleLogin(appState),
                              icon: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.login_rounded),
                              label: Text(_submitting ? 'Logging In...' : 'Login'),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: (_submitting || _googleSubmitting)
                                  ? null
                                  : () => _handleSignUp(appState),
                              icon: const Icon(Icons.person_add_alt_1_outlined),
                              label: const Text('Sign Up'),
                            ),
                          ] else ...[
                            FilledButton.icon(
                              onPressed: (_submitting || _googleSubmitting)
                                  ? null
                                  : () => _handleSignUp(appState),
                              icon: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.person_add_alt_1_outlined),
                              label: Text(
                                _submitting
                                    ? 'Submitting Request...'
                                    : 'Sign Up',
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: (_submitting || _googleSubmitting)
                                  ? null
                                  : () => _handleLogin(appState),
                              icon: const Icon(Icons.login_rounded),
                              label: const Text('Login'),
                            ),
                          ],
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border(isDark),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'or with Google',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.mutedText(isDark),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border(isDark),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: (_submitting || _googleSubmitting)
                                ? null
                                : () => _handleGoogleSignIn(appState),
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
                          const SizedBox(height: 6),
                          Text(
                            appState.isAppsScriptConfigured &&
                                    !appState.hasEmailPasswordServerConfigured
                                ? 'Uses Google Apps Script approval directly (no WTMG email/password server needed). New accounts stay PENDING until approved.'
                                : 'Google sign-in verifies your email identity only. New accounts stay PENDING until an assigned approver confirms access.',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                              height: 1.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 6,
                            children: [
                              TextButton(
                                onPressed: (_submitting || _googleSubmitting)
                                    ? null
                                    : () => Navigator.of(context)
                                        .pushReplacementNamed(
                                          RouteNames.authResetPassword,
                                        ),
                                child: const Text('Reset Password'),
                              ),
                              TextButton(
                                onPressed: (_submitting || _googleSubmitting)
                                    ? null
                                    : () => Navigator.of(context)
                                        .pushReplacementNamed(
                                          RouteNames.authConfirmEmail,
                                        ),
                                child: const Text('Verify Email'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border(isDark),
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'or preview locally',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.mutedText(isDark),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  height: 1,
                                  color: AppColors.border(isDark),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: (_submitting || _googleSubmitting)
                                ? null
                                : () => _handleEnterDemo(appState),
                            icon: const Icon(Icons.visibility_outlined),
                            label: const Text('Enter Demo Dashboard'),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Local demo mode uses entered details (or demo defaults) without a workspace server. It is not an authenticated session, does not verify your details, and grants no admin privileges.',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                              height: 1.35,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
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

class _AuthModeTab extends StatelessWidget {
  const _AuthModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: selected ? AppColors.surface(isDark) : Colors.transparent,
      borderRadius: BorderRadius.circular(7),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected
                  ? AppColors.primaryText(isDark)
                  : AppColors.mutedText(isDark),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
