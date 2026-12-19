enum AccountState {
  signedOut(
    label: 'Signed out',
    description: 'Sign in with your verified workspace account.',
  ),
  emailUnverified(
    label: 'Email unverified',
    description: 'Confirm your institutional email before approval.',
  ),
  approvalPending(
    label: 'Approval pending',
    description: 'Waiting for a group Owner or Developer to approve your account.',
  ),
  approved(
    label: 'Approved',
    description: 'Active account verified by the server.',
  ),
  rejected(
    label: 'Rejected',
    description: 'Your registration request was declined by a group administrator.',
  ),
  deactivated(
    label: 'Deactivated',
    description: 'This account has been deactivated by a group Owner.',
  ),
  offlineCached(
    label: 'Offline (cached)',
    description: 'Server temporarily unreachable; showing cached permitted workspace.',
  ),
  sessionExpired(
    label: 'Session expired',
    description: 'Your session expired or was revoked. Please sign in again.',
  );

  const AccountState({
    required this.label,
    required this.description,
  });

  final String label;
  final String description;

  static AccountState fromServerString(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'active':
      case 'approved':
        return AccountState.approved;
      case 'pending_verification':
      case 'email_unverified':
        return AccountState.emailUnverified;
      case 'pending_approval':
      case 'approval_pending':
        return AccountState.approvalPending;
      case 'rejected':
        return AccountState.rejected;
      case 'deactivated':
        return AccountState.deactivated;
      case 'session_expired':
        return AccountState.sessionExpired;
      case 'offline_cached':
        return AccountState.offlineCached;
      default:
        return AccountState.signedOut;
    }
  }
}

enum ApprovalDecisionStatus {
  pending('pending'),
  approved('approved'),
  rejected('rejected'),
  expired('expired');

  const ApprovalDecisionStatus(this.wireValue);
  final String wireValue;

  static ApprovalDecisionStatus fromServerString(String? raw) {
    switch ((raw ?? '').trim().toLowerCase()) {
      case 'approved':
        return ApprovalDecisionStatus.approved;
      case 'rejected':
        return ApprovalDecisionStatus.rejected;
      case 'expired':
        return ApprovalDecisionStatus.expired;
      default:
        return ApprovalDecisionStatus.pending;
    }
  }
}
