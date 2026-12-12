import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';

class ConfirmEmailScreen extends StatelessWidget {
  const ConfirmEmailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Confirmation State'),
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
                Icon(
                  Icons.mark_email_read_outlined,
                  size: 48,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Confirm Your Institutional Email',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'In a connected deployment, a verification link would be sent to your group address. ${AppStrings.authDemoNotice}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed(RouteNames.authPendingApproval),
                  child: const Text('Simulate Email Confirmed -> Pending Approval'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Demo state: No email was sent (not connected to backend).',
                        ),
                      ),
                    );
                  },
                  child: const Text('Resend Confirmation (Demo Only)'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed(RouteNames.authSignIn),
                  child: const Text('Back to Sign In Demo'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
