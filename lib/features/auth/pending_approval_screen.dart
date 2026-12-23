import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/navigation/route_names.dart';
import '../../core/widgets/app_card.dart';
import '../../data/models/account_status.dart';
import '../../data/services/apps_script_auth_service.dart';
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
    if (appState.isGoogleAppsScriptPending) {
      final res = await appState.refreshGoogleApprovalStatus();
      if (!mounted) return;
      setState(() {
        _checking = false;
        if (res.isApproved) {
          _statusNote = 'Your account has been approved! Entering workspace...';
        } else {
          _statusNote = res.message;
        }
      });
      if (res.isApproved ||
          res.isRejected ||
          res.status == GoogleAuthStatus.roleRequired) {
        final isRootShell =
            ModalRoute.of(context)?.settings.name == RouteNames.home;
        if (!isRootShell) {
          Navigator.of(context)
              .pushNamedAndRemoveUntil(RouteNames.home, (route) => false);
        }
      }
      return;
    }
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
                  appState.pendingApprovalEmailSent
                      ? 'Approval Request Sent'
                      : 'Awaiting Approver Review',
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  appState.pendingApprovalEmailSent
                      ? 'Your request is saved and the backend confirmed sending an approval email to ${appState.pendingApproverLabel.isNotEmpty ? appState.pendingApproverLabel : 'your assigned approver'}. Access to the workspace stays blocked until approved.'
                      : appState.pendingApprovalEmailStatus == 'approver_not_configured'
                          ? 'Your request is saved, but no approver email is configured for this role yet.'
                          : appState.pendingApprovalEmailStatus == 'mail_not_configured' ||
                                  appState.pendingApprovalEmailStatus == 'not_configured'
                              ? 'Your request is saved, but no approval email was sent because email delivery is not configured yet.'
                              : appState.pendingApprovalEmailStatus == 'quota_exceeded'
                                  ? 'Your request is saved, but the daily Apps Script email quota was reached so no approval email was sent.'
                                  : appState.pendingApprovalEmailStatus == 'delivery_failed' ||
                                          appState.pendingApprovalEmailStatus == 'failed'
                                      ? 'Your request is saved, but sending the approval email failed. Contact your administrator to review your request.'
                                      : 'Your request is pending approval. Access to the workspace stays blocked until an authorized approver activates your account.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.mutedText(isDark),
                  ),
                  textAlign: TextAlign.center,
                ),
                if ((pendingEmail ?? '').isNotEmpty ||
                    requestedRank != null ||
                    appState.pendingRequestId.isNotEmpty ||
                    (appState.pendingMobileNumber ?? '').isNotEmpty ||
                    appState.pendingApproverLabel.isNotEmpty) ...[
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
                        if (appState.pendingRequestId.isNotEmpty) ...[
                          Text(
                            'Request ID: ${appState.pendingRequestId}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        if ((pendingEmail ?? '').isNotEmpty)
                          Text(
                            'Account: $pendingEmail',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        if ((appState.pendingMobileNumber ?? '').isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Mobile: ${appState.pendingMobileNumber}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                            ),
                          ),
                        ],
                        if (requestedRank != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Requested Academic Role: ${requestedRank.label}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                            ),
                          ),
                        ],
                        if (appState.pendingApproverLabel.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Assigned Approver: ${appState.pendingApproverLabel}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.mutedText(isDark),
                            ),
                          ),
                        ],
                        if (appState.pendingApprovalEmailStatus.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            appState.pendingApprovalEmailSent
                                ? 'Approver Email: Confirmed sent'
                                : 'Approver Email: Not sent (${appState.pendingApprovalEmailReason ?? appState.pendingApprovalEmailStatus})',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: appState.pendingApprovalEmailSent
                                  ? AppColors.success(isDark)
                                  : AppColors.warning(isDark),
                              fontWeight: FontWeight.w600,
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
                  onPressed: _checking
                      ? null
                      : () async {
                          final isRootShell =
                              ModalRoute.of(context)?.settings.name ==
                                  RouteNames.home;
                          final navigator = Navigator.of(context);
                          await appState.signOut();
                          if (!mounted) return;
                          if (!isRootShell) {
                            navigator.pushNamedAndRemoveUntil(
                              RouteNames.home,
                              (route) => false,
                            );
                          }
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
