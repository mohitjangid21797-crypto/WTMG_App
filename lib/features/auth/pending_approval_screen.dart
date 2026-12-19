import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/account_status.dart';
import '../../state/app_state.dart';

class PendingApprovalScreen extends StatefulWidget {
  const PendingApprovalScreen({super.key});

  @override
  State<PendingApprovalScreen> createState() => _PendingApprovalScreenState();
}

class _PendingApprovalScreenState extends State<PendingApprovalScreen> {
  bool _checking = false;
  String? _statusNote;

  Future<void> _checkStatus(AppState appState) async {
    setState(() {
      _checking = true;
      _statusNote = null;
    });
    if (appState.sessionToken != null) {
      await appState.refreshSessionStatus();
      if (!mounted) return;
      setState(() {
        _checking = false;
        _statusNote = appState.accountState == AccountState.approved
            ? 'Your account has been approved! Entering workspace...'
            : (appState.statusMessage ??
                'Still awaiting Owner or Developer approval.');
      });
    } else {
      setState(() {
        _checking = false;
        _statusNote =
            'Once an Owner or Developer approves your registration, tap Sign In below to enter the workspace.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final pendingEmail = appState.pendingEmail;
    final requestedRank = appState.pendingRequestedRank;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Approval'),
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
                  Icons.hourglass_top_rounded,
                  size: 48,
                  color: AppColors.warning(isDark),
                ),
                const SizedBox(height: 12),
                Text(
                  'Awaiting Owner or Developer Approval',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Your institutional email is verified, and workspace Owners and Developers have been notified. Access to group data remains blocked until an administrator approves your account.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText(isDark),
                  ),
                  textAlign: TextAlign.center,
                ),
                if ((pendingEmail ?? '').isNotEmpty || requestedRank != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.subtleSurface(isDark),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border(isDark)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((pendingEmail ?? '').isNotEmpty)
                          Text(
                            'Account: $pendingEmail',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if (requestedRank != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Requested Academic Role: ${requestedRank.label}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (_statusNote != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _statusNote!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.accent(isDark),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _checking ? null : () => _checkStatus(appState),
                  child: Text(
                    _checking ? 'Checking Status...' : 'Check Approval Status',
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () {
                    appState.signOut();
                    Navigator.of(context)
                        .pushReplacementNamed(RouteNames.authSignIn);
                  },
                  child: const Text('Sign In / Use Different Account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
