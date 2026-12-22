import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/account_status.dart';
import '../../state/app_state.dart';

class ConfirmEmailScreen extends StatefulWidget {
  const ConfirmEmailScreen({super.key});

  @override
  State<ConfirmEmailScreen> createState() => _ConfirmEmailScreenState();
}

class _ConfirmEmailScreenState extends State<ConfirmEmailScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();
  bool _submitting = false;
  String? _feedback;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final pending = AppStateScope.of(context).pendingEmail;
      if (pending != null && pending.isNotEmpty) {
        _emailController.text = pending;
      }
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _verifyToken(AppState appState) async {
    final token = _tokenController.text.trim();
    if (token.isEmpty) {
      setState(() => _feedback = 'Paste the verification token from your email.');
      return;
    }
    setState(() {
      _submitting = true;
      _feedback = null;
    });
    final res = await appState.verifyEmailToken(token);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _feedback = res.message;
    });
    if (res.ok) {
      if (res.nextState == AccountState.approved) {
        Navigator.of(context).pushReplacementNamed(RouteNames.authSignIn);
      } else if (res.nextState == AccountState.approvalPending) {
        Navigator.of(context)
            .pushReplacementNamed(RouteNames.authPendingApproval);
      }
    }
  }

  Future<void> _resend(AppState appState) async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      setState(() => _feedback = 'Enter your email address to resend.');
      return;
    }
    setState(() => _submitting = true);
    final msg = await appState.resendVerification(email);
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _feedback = msg;
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Email Verification'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 480,
          child: AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(
                  Icons.mark_email_read_outlined,
                  size: 48,
                  color: AppColors.accent(isDark),
                ),
                const SizedBox(height: 12),
                Text(
                  'Verify Your Institutional Email',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Confirm your email link or paste the verification token below. Allowlisted accounts activate immediately after email verification; all others are routed to their assigned approver.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText(isDark),
                  ),
                  textAlign: TextAlign.center,
                ),
                if ((appState.statusMessage ?? '').isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: (appState.pendingVerificationEmailSent
                              ? AppColors.success(isDark)
                              : AppColors.warning(isDark))
                          .withAlpha(isDark ? 32 : 18),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: (appState.pendingVerificationEmailSent
                                ? AppColors.success(isDark)
                                : AppColors.warning(isDark))
                            .withAlpha(90),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.statusMessage!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: appState.pendingVerificationEmailSent
                                ? AppColors.success(isDark)
                                : AppColors.warning(isDark),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (appState.pendingApproverLabel.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Assigned Approver: ${appState.pendingApproverLabel}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Account Email',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tokenController,
                  decoration: const InputDecoration(
                    labelText: 'Verification Token',
                    hintText: 'Paste token from verification email',
                    prefixIcon: Icon(Icons.key_outlined),
                  ),
                ),
                if (_feedback != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    _feedback!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.accent(isDark),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _submitting ? null : () => _verifyToken(appState),
                  child: Text(_submitting ? 'Verifying...' : 'Confirm Email'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _submitting ? null : () => _resend(appState),
                  child: const Text('Resend Verification Email'),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () {
                    appState.signOut();
                    Navigator.of(context)
                        .pushReplacementNamed(RouteNames.authSignIn);
                  },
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
