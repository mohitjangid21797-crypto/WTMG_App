import 'package:material_ui/material_ui.dart';
import '../../core/constants/app_colors.dart';
import '../../core/layout/content_width.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/app_section_header.dart';
import '../../core/widgets/status_chip.dart';
import '../../state/app_state.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final TextEditingController _currentPwdForPwdController =
      TextEditingController();
  final TextEditingController _newPwdController = TextEditingController();
  final TextEditingController _currentPwdForEmailController =
      TextEditingController();
  final TextEditingController _newEmailController = TextEditingController();

  bool _busy = false;
  String? _feedback;

  @override
  void dispose() {
    _currentPwdForPwdController.dispose();
    _newPwdController.dispose();
    _currentPwdForEmailController.dispose();
    _newEmailController.dispose();
    super.dispose();
  }

  Future<void> _submitPasswordChange(AppState appState) async {
    final current = _currentPwdForPwdController.text;
    final next = _newPwdController.text;
    if (current.isEmpty || next.length < 8) {
      setState(
        () => _feedback =
            'Enter your current password and a new password of at least 8 characters.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _feedback = null;
    });
    final res = await appState.changePassword(
      currentPassword: current,
      newPassword: next,
    );
    if (!mounted) return;
    _currentPwdForPwdController.clear();
    _newPwdController.clear();
    setState(() {
      _busy = false;
      _feedback = res.message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
  }

  Future<void> _submitEmailChange(AppState appState) async {
    final current = _currentPwdForEmailController.text;
    final nextEmail = _newEmailController.text.trim();
    if (current.isEmpty || !nextEmail.contains('@')) {
      setState(
        () => _feedback =
            'Current password and a valid new email address are required.',
      );
      return;
    }
    setState(() {
      _busy = true;
      _feedback = null;
    });
    final res = await appState.changeEmail(
      currentPassword: current,
      newEmail: nextEmail,
    );
    if (!mounted) return;
    _currentPwdForEmailController.clear();
    if (res.ok) _newEmailController.clear();
    setState(() {
      _busy = false;
      _feedback = res.message;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.message)),
    );
  }

  Future<void> _confirmSignOut(
    BuildContext context,
    AppState appState, {
    bool allDevices = false,
  }) async {
    final navigator = Navigator.of(context);
    final isDemo = appState.isDemoMode;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: Text(
          isDemo
              ? 'Exit Demo Mode?'
              : (allDevices ? 'Sign Out All Devices?' : 'Sign Out?'),
        ),
        content: Text(
          isDemo
              ? 'This clears the local demo preview from memory and returns to the login screen without affecting any server account.'
              : (allDevices
                  ? 'This revokes all active sessions for your account across every device while keeping your saved workspace server URL.'
                  : 'Your secure session token and cached user data will be cleared from this device while keeping the workspace server address.'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogCtx).pop(true),
            child: Text(isDemo ? 'Exit Demo' : 'Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.signOut(allDevices: allDevices);
      navigator.popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = AppColors.accent(isDark);
    final success = AppColors.success(isDark);
    final warning = AppColors.warning(isDark);
    final danger = AppColors.danger(isDark);
    final user = appState.userState.currentUser;
    final isServerMode = appState.isServerConfigured;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account'),
      ),
      body: SingleChildScrollView(
        child: ContentWidth(
          maxWidth: 680,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: user.avatarColor,
                          foregroundColor: Colors.white,
                          child: Text(
                            user.initials,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user.displayName,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                user.emailPlaceholder.isEmpty
                                    ? 'Local account'
                                    : user.emailPlaceholder,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.mutedText(isDark),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        StatusChip(
                          label: appState.isDemoMode
                              ? 'Local Demo (Unauthenticated)'
                              : appState.accountState.label,
                          color: appState.isDemoMode || appState.isOfflineCached
                              ? warning
                              : success,
                        ),
                        StatusChip(
                          label: appState.isDemoMode
                              ? 'Details Unverified'
                              : (user.emailVerified
                                  ? 'Email Verified'
                                  : 'Email Unverified'),
                          color: !appState.isDemoMode && user.emailVerified
                              ? success
                              : warning,
                        ),
                        StatusChip(
                          label: 'Rank: ${user.academicRank.label}',
                          color: accent,
                        ),
                        ...user.effectiveAdminRoles.map(
                          (role) => StatusChip(
                            label: role.label,
                            color: AppColors.violet(isDark),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      appState.isDemoMode
                          ? 'Mode: Local demo session (not authenticated, no server connected)'
                          : appState.isGoogleAppsScriptMode
                              ? 'Mode: Google OAuth + Apps Script (approval verified by Sheet backend)'
                              : (isServerMode
                                  ? 'Server: ${appState.serverUrl}'
                                  : 'Mode: Local offline workspace (server features inactive)'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.mutedText(isDark),
                      ),
                    ),
                    if (user.categoryAdminReason != null &&
                        user.categoryAdminReason!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        user.categoryAdminReason!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText(isDark),
                        ),
                      ),
                    ],
                    if (isServerMode) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () async {
                                setState(() => _busy = true);
                                await appState.refreshSessionStatus();
                                if (mounted) setState(() => _busy = false);
                              },
                        icon: const Icon(Icons.sync_rounded, size: 18),
                        label: const Text('Refresh Server Status & Sync'),
                      ),
                    ] else if (appState.isGoogleAppsScriptMode) ...[
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () async {
                                setState(() => _busy = true);
                                final res = await appState
                                    .refreshGoogleApprovalStatus();
                                if (mounted) {
                                  setState(() {
                                    _busy = false;
                                    _feedback = res.message;
                                  });
                                }
                              },
                        icon: const Icon(Icons.sync_rounded, size: 18),
                        label: const Text('Refresh Approval Status'),
                      ),
                    ],
                  ],
                ),
              ),
              if (_feedback != null) ...[
                const SizedBox(height: 12),
                AppCard(
                  backgroundColor: AppColors.subtleSurface(isDark),
                  padding: const EdgeInsets.all(14),
                  child: Text(_feedback!, style: theme.textTheme.bodySmall),
                ),
              ],
              if (isServerMode) ...[
                const SizedBox(height: 20),
                const AppSectionHeader(
                  title: 'Change Password',
                  subtitle: 'Re-enter your current password to confirm',
                ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _currentPwdForPwdController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Current Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _newPwdController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'New Password (min 8 characters)',
                          prefixIcon: Icon(Icons.lock_reset_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : () => _submitPasswordChange(appState),
                        child: const Text('Update Password'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const AppSectionHeader(
                  title: 'Change Institutional Email',
                  subtitle:
                      'Requires current password. Existing email stays active until verified.',
                ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _currentPwdForEmailController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Current Password',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _newEmailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'New Email Address',
                          prefixIcon: Icon(Icons.alternate_email),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Owner and Developer privileges are re-evaluated automatically by the server only after the new email is verified.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppColors.mutedText(isDark),
                        ),
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton(
                        onPressed:
                            _busy ? null : () => _submitEmailChange(appState),
                        child: const Text('Send Verification to New Email'),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              const AppSectionHeader(title: 'Session & Sign Out'),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.logout_rounded, color: danger),
                      title: Text(
                        appState.isDemoMode
                            ? 'Exit Demo Mode'
                            : 'Sign Out on This Device',
                        style: TextStyle(
                          color: danger,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        appState.isDemoMode
                            ? 'Clears the local demo preview and returns to the login screen.'
                            : 'Clears secure token and cached user data while keeping the server address.',
                      ),
                      onTap: () => _confirmSignOut(context, appState),
                    ),
                    if (isServerMode) ...[
                      Divider(
                        height: 1,
                        indent: 56,
                        color: AppColors.border(isDark),
                      ),
                      ListTile(
                        leading: Icon(Icons.devices_other_outlined, color: danger),
                        title: Text(
                          'Sign Out All Devices',
                          style: TextStyle(
                            color: danger,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text(
                          'Revoke every active session token on the server.',
                        ),
                        onTap: () => _confirmSignOut(
                          context,
                          appState,
                          allDevices: true,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
