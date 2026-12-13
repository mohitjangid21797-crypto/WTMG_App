import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../state/app_state.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorText;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final appState = AppStateScope.of(context);
      if (appState.userState.hasUsers) {
        _emailController.text = appState.userState.currentUser.emailPlaceholder;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignIn(AppState appState) {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _errorText = 'Please enter your member email.');
      return;
    }
    final ok = appState.userState.signInByEmail(email);
    if (!ok) {
      setState(
        () => _errorText =
            'No workspace member found with that email. Use Request Access below.',
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Signed in as ${appState.userState.currentUser.displayName}.'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);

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
                  gradient: AppColors.azureHeroGradient(
                    isDark: theme.brightness == Brightness.dark,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: theme.brightness == Brightness.dark
                      ? null
                      : [
                          BoxShadow(
                            color: AppColors.tealDeep.withAlpha(46),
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
                        color: Colors.white.withAlpha(28),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.water_drop_outlined,
                        color: AppColors.amberAccent,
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
                              color: Colors.white.withAlpha(225),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Member Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Passcode (Optional in Local Mode)',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                if (_errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _errorText!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
                if (appState.userState.users.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Quick Select Member',
                    style: theme.textTheme.labelMedium,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: appState.userState.users
                        .where((u) => u.emailPlaceholder.isNotEmpty)
                        .map(
                          (u) => ActionChip(
                            label: Text(u.displayName),
                            onPressed: () {
                              setState(() {
                                _emailController.text = u.emailPlaceholder;
                                _errorText = null;
                              });
                            },
                          ),
                        )
                        .toList(),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () => _handleSignIn(appState),
                  icon: const Icon(Icons.login_rounded),
                  label: const Text('Sign In to Workspace'),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(RouteNames.authSignUp),
                      child: const Text('Request Access'),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(RouteNames.authResetPassword),
                      child: const Text('Reset Password'),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(RouteNames.authConfirmEmail),
                      child: const Text('Email Confirm'),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(RouteNames.authPendingApproval),
                      child: const Text('Pending Approval'),
                    ),
                  ],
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
