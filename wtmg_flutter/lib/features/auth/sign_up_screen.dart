import 'package:flutter/material.dart';
import '../../core/constants/app_strings.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/demo_data_badge.dart';
import '../../data/models/academic_rank.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final TextEditingController _nameController =
      TextEditingController(text: 'Demo Scholar');
  final TextEditingController _emailController =
      TextEditingController(text: 'scholar@wtmg-demo.edu');
  AcademicRank _selectedRank = AcademicRank.mtech;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demo Sign Up'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: DemoDataBadge(label: 'Auth Demo Only'),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 520,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Request Research Group Access',
                  style: theme.textTheme.titleLarge?.copyWith(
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
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Display Name (Demo)',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email Placeholder',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<AcademicRank>(
                  value: _selectedRank,
                  decoration: const InputDecoration(
                    labelText: 'Academic Rank',
                  ),
                  items: AcademicRank.values
                      .map(
                        (rank) => DropdownMenuItem(
                          value: rank,
                          child: Text(rank.label),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedRank = value);
                    }
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context)
                      .pushReplacementNamed(RouteNames.authConfirmEmail),
                  child: const Text('Continue to Email Confirmation Demo'),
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
