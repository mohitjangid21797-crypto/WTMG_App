import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../state/app_state.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  bool _submitting = false;
  String? _statusMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  Future<void> _requestReset(AppState appState) async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;
    setState(() => _submitting = true);
    final res = await appState.requestPasswordReset(email);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _statusMessage = res.message;
    });
  }

  Future<void> _confirmReset(AppState appState) async {
    final token = _tokenController.text.trim();
    final password = _newPasswordController.text;
    if (token.isEmpty || password.length < 8) {
      setState(
        () => _statusMessage =
            'Enter the reset token and a new password of at least 8 characters.',
      );
      return;
    }
    setState(() => _submitting = true);
    final res = await appState.resetPasswordWithToken(
      token: token,
      newPassword: password,
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _statusMessage = res.message;
    });
    if (res.ok) {
      _newPasswordController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message)),
      );
      Navigator.of(context).pushReplacementNamed(RouteNames.authSignIn);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Password Reset'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 480,
          child: AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Reset Password', style: theme.textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  'Request a single-use password reset token by email, then set a new password.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.mutedText(isDark),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Account Email',
                    hintText: 'name@university.edu',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _submitting ? null : () => _requestReset(appState),
                  child: const Text('Request Reset Email'),
                ),
                const SizedBox(height: 20),
                Divider(color: AppColors.border(isDark)),
                const SizedBox(height: 14),
                TextField(
                  controller: _tokenController,
                  decoration: const InputDecoration(
                    labelText: 'Reset Token',
                    prefixIcon: Icon(Icons.key_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _newPasswordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password (min 8 characters)',
                    prefixIcon: Icon(Icons.lock_reset_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _submitting ? null : () => _confirmReset(appState),
                  child: const Text('Set New Password'),
                ),
                if (_statusMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.subtleSurface(isDark),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.border(isDark)),
                    ),
                    child: Text(
                      _statusMessage!,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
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
    );
  }
}
