import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/account_status.dart';
import '../../state/app_state.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _serverController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorText;
  bool _submitting = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      _serverController.text = appState.serverUrl;
      if (appState.pendingEmail != null && appState.pendingEmail!.isNotEmpty) {
        _emailController.text = appState.pendingEmail!;
      } else if (appState.userState.hasUsers) {
        _emailController.text = appState.userState.currentUser.emailPlaceholder;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _serverController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn(AppState appState) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final server = _serverController.text.trim();

    if (server.isEmpty) {
      setState(() => _errorText = 'Enter your workspace server URL.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _errorText = 'Please enter a valid institutional email.');
      return;
    }
    if (password.isEmpty) {
      setState(() => _errorText = 'Please enter your account password.');
      return;
    }

    setState(() {
      _errorText = null;
      _submitting = true;
    });

    final result = await appState.signIn(
      email: email,
      password: password,
      overrideServerUrl: server,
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

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isExpired = appState.accountState == AccountState.sessionExpired;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 480,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: AppColors.azureHeroGradient(isDark: isDark),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: AppColors.canalDark.withAlpha(isDark ? 65 : 0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accent(isDark)
                          .withAlpha(isDark ? 28 : 44),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.canalDark.withAlpha(42),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.canalDark.withAlpha(80),
                        ),
                      ),
                      child: const Icon(
                        Icons.workspaces_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WTMG Research Workspace',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            AppStrings.authDemoNotice,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withAlpha(220),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (isExpired) ...[
                const SizedBox(height: 12),
                AppCard(
                  backgroundColor:
                      AppColors.warning(isDark).withAlpha(isDark ? 36 : 24),
                  borderColor: AppColors.warning(isDark).withAlpha(110),
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        color: AppColors.warning(isDark),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          appState.statusMessage ??
                              'Your session expired. Sign in again to restore access.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.warning(isDark),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _serverController,
                      keyboardType: TextInputType.url,
                      decoration: const InputDecoration(
                        labelText: 'Workspace Server URL',
                        hintText: 'https://wtmg.example.edu',
                        prefixIcon: Icon(Icons.dns_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Institutional Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _handleSignIn(appState),
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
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
                    FilledButton.icon(
                      onPressed:
                          _submitting ? null : () => _handleSignIn(appState),
                      icon: const Icon(Icons.login_rounded),
                      label: Text(_submitting
                          ? 'Signing In...'
                          : 'Sign In to Workspace'),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            if (_serverController.text.trim().isNotEmpty) {
                              appState.saveServerEndpoint(_serverController.text);
                            }
                            Navigator.of(context)
                                .pushReplacementNamed(RouteNames.authSignUp);
                          },
                          child: const Text('Request Access'),
                        ),
                        OutlinedButton(
                          onPressed: () => Navigator.of(context)
                              .pushReplacementNamed(
                            RouteNames.authResetPassword,
                          ),
                          child: const Text('Reset Password'),
                        ),
                        OutlinedButton(
                          onPressed: () => Navigator.of(context)
                              .pushReplacementNamed(
                            RouteNames.authConfirmEmail,
                          ),
                          child: const Text('Verify Email'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () => appState.signOut(clearServerUrl: true),
                      child: const Text('Switch Server or Use Local Mode'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
