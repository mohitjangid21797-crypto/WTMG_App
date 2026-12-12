import 'package:material_ui/material_ui.dart';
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
          child: AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'WTMG Research Workspace',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 6),
                Text(
                  AppStrings.authDemoNotice,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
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
        ),
      ),
    );
  }
}
