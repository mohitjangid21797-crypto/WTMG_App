import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final TextEditingController _emailController =
      TextEditingController(text: 'priya.kulkarni@wtmg-demo.edu');
  final TextEditingController _passwordController =
      TextEditingController(text: '••••••••••••');

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo Sign In'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(label: 'Auth Demo Only'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 480,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'WTMG Research Workspace',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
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
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Institutional Email (Demo Placeholder)',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Password (Not Collected)',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.login),
                  label: const Text('Return to Demo Workspace'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(RouteNames.authSignUp),
                      child: const Text('Sign Up Demo'),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(RouteNames.authResetPassword),
                      child: const Text('Reset Password'),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context)
                          .pushReplacementNamed(RouteNames.authConfirmEmail),
                      child: const Text('Email Confirmation'),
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
