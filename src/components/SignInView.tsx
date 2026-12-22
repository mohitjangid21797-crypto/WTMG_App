import React, { useState } from 'react';
import {
  BadgeCheck,
  Eye,
  EyeOff,
  LayoutDashboard,
  Lock,
  LogIn,
  Mail,
  Phone,
  ShieldAlert,
  StickyNote,
  User,
  UserPlus,
  Layers,
} from 'lucide-react';
import {
  ACADEMIC_RANKS,
  type AcademicRankKey,
  type PendingNotice,
} from '../types';

interface SignInViewProps {
  onEnterDemo: (input: {
    displayName?: string;
    email?: string;
    academicRank?: AcademicRankKey;
  }) => void;
  onRealLogin: (input: {
    email: string;
    password: string;
    academicRank: AcademicRankKey;
  }) => Promise<{ ok: boolean; error?: string }>;
  onRealSignUp: (input: {
    displayName: string;
    email: string;
    password: string;
    mobileNumber: string;
    academicRank: AcademicRankKey;
    note: string;
  }) => Promise<{ ok: boolean; error?: string; pending?: PendingNotice }>;
  pendingNotice: PendingNotice | null;
  onClearPending: () => void;
}

const EMAIL_REGEX = /^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$/;

export const SignInView: React.FC<SignInViewProps> = ({
  onEnterDemo,
  onRealLogin,
  onRealSignUp,
  pendingNotice,
  onClearPending,
}) => {
  const [isSignUp, setIsSignUp] = useState(false);
  const [displayName, setDisplayName] = useState('');
  const [email, setEmail] = useState('');
  const [mobileNumber, setMobileNumber] = useState('');
  const [password, setPassword] = useState('');
  const [note, setNote] = useState('');
  const [rank, setRank] = useState<AcademicRankKey | ''>('');
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    const trimmedEmail = email.trim().toLowerCase();
    if (!EMAIL_REGEX.test(trimmedEmail)) {
      setError('Enter a valid email address.');
      return;
    }
    if (!password) {
      setError('Enter your password.');
      return;
    }
    if (!rank) {
      setError('Please select your role.');
      return;
    }

    if (isSignUp) {
      if (!displayName.trim()) {
        setError('Enter your full name.');
        return;
      }
      if (
        password.length < 8 ||
        !/[A-Z]/.test(password) ||
        !/[a-z]/.test(password) ||
        !/\d/.test(password)
      ) {
        setError('Password needs 8+ chars with uppercase, lowercase, and a number.');
        return;
      }
      const trimmedMobile = mobileNumber.trim();
      if (trimmedMobile) {
        const digits = trimmedMobile.replace(/\D/g, '');
        if (!/^[+\d\s\-()]{7,24}$/.test(trimmedMobile) || digits.length < 7 || digits.length > 15) {
          setError('Enter a valid mobile number (7–15 digits) or leave it blank.');
          return;
        }
      }

      setSubmitting(true);
      const res = await onRealSignUp({
        displayName: displayName.trim(),
        email: trimmedEmail,
        password,
        mobileNumber: trimmedMobile,
        academicRank: rank,
        note: note.trim(),
      });
      setSubmitting(false);
      if (!res.ok) {
        setError(res.error ?? 'Unable to submit registration request.');
      } else {
        setPassword('');
      }
      return;
    }

    setSubmitting(true);
    const res = await onRealLogin({
      email: trimmedEmail,
      password,
      academicRank: rank,
    });
    setSubmitting(false);
    if (!res.ok) {
      setError(res.error ?? 'Unable to sign in.');
    } else {
      setPassword('');
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center px-4 py-8 bg-slate-50 dark:bg-slate-950">
      <div className="w-full max-w-[440px]">
        {/* Brand lockup */}
        <div className="flex flex-col items-center text-center mb-6">
          <div className="w-11 h-11 rounded-xl bg-[#0A6670] text-white flex items-center justify-center shadow-sm mb-3">
            <Layers className="w-6 h-6" />
          </div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-slate-100">
            WTMG Workspace
          </h1>
          <p className="text-sm text-slate-500 dark:text-slate-400 mt-1">
            {isSignUp
              ? 'Request access with administrator approval'
              : 'Sign in with your approved workspace account'}
          </p>
        </div>

        <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 shadow-sm p-5 sm:p-6">
          {pendingNotice ? (
            <div className="space-y-4">
              <div
                className={`rounded-xl border p-4 text-sm ${
                  pendingNotice.emailSent
                    ? 'border-emerald-200 bg-emerald-50 text-emerald-900 dark:border-emerald-800 dark:bg-emerald-950/40 dark:text-emerald-200'
                    : 'border-amber-200 bg-amber-50 text-amber-900 dark:border-amber-800 dark:bg-amber-950/40 dark:text-amber-200'
                }`}
              >
                <div className="flex items-start gap-2.5">
                  <ShieldAlert className="w-5 h-5 shrink-0 mt-0.5" />
                  <div className="space-y-1">
                    <p className="font-semibold">
                      {pendingNotice.emailSent
                        ? 'Verification / Approval Request Sent'
                        : 'Pending Approval (Email Not Sent)'}
                    </p>
                    <p className="text-xs leading-relaxed opacity-90">{pendingNotice.message}</p>
                  </div>
                </div>
              </div>
              <div className="rounded-xl bg-slate-50 dark:bg-slate-800/60 border border-slate-200 dark:border-slate-700 p-3 text-xs space-y-1 text-slate-600 dark:text-slate-300">
                <p>
                  <span className="font-semibold text-slate-900 dark:text-slate-100">Account:</span>{' '}
                  {pendingNotice.email}
                </p>
                {pendingNotice.mobileNumber && (
                  <p>
                    <span className="font-semibold text-slate-900 dark:text-slate-100">Mobile:</span>{' '}
                    {pendingNotice.mobileNumber}
                  </p>
                )}
                {pendingNotice.approverLabel && (
                  <p>
                    <span className="font-semibold text-slate-900 dark:text-slate-100">
                      Assigned Approver:
                    </span>{' '}
                    {pendingNotice.approverLabel}
                  </p>
                )}
              </div>
              <button
                type="button"
                onClick={onClearPending}
                className="w-full py-2.5 px-4 rounded-xl bg-[#0A6670] text-white text-sm font-semibold hover:bg-[#08535B] transition-colors"
              >
                Back to Sign In
              </button>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="space-y-3.5">
              {/* Segmented mode switcher */}
              <div className="grid grid-cols-2 gap-1 p-1 rounded-xl bg-slate-100 dark:bg-slate-800 border border-slate-200 dark:border-slate-700 mb-4">
                <button
                  type="button"
                  onClick={() => {
                    setIsSignUp(false);
                    setError(null);
                  }}
                  className={`py-2 text-xs font-semibold rounded-lg transition-colors ${
                    !isSignUp
                      ? 'bg-white dark:bg-slate-900 text-slate-900 dark:text-slate-100 shadow-xs'
                      : 'text-slate-500 dark:text-slate-400 hover:text-slate-800 dark:hover:text-slate-200'
                  }`}
                >
                  Login
                </button>
                <button
                  type="button"
                  onClick={() => {
                    setIsSignUp(true);
                    setError(null);
                  }}
                  className={`py-2 text-xs font-semibold rounded-lg transition-colors ${
                    isSignUp
                      ? 'bg-white dark:bg-slate-900 text-slate-900 dark:text-slate-100 shadow-xs'
                      : 'text-slate-500 dark:text-slate-400 hover:text-slate-800 dark:hover:text-slate-200'
                  }`}
                >
                  Sign Up
                </button>
              </div>

              {isSignUp && (
                <div>
                  <label className="block text-xs font-medium text-slate-700 dark:text-slate-300 mb-1">
                    Full Name
                  </label>
                  <div className="relative">
                    <User className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                    <input
                      type="text"
                      value={displayName}
                      onChange={(e) => setDisplayName(e.target.value)}
                      placeholder="Enter your full name"
                      className="w-full pl-9 pr-3 py-2 text-sm rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-950 text-slate-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-[#0A6670]/40"
                    />
                  </div>
                </div>
              )}

              <div>
                <label className="block text-xs font-medium text-slate-700 dark:text-slate-300 mb-1">
                  Email Address
                </label>
                <div className="relative">
                  <Mail className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="name@university.edu"
                    className="w-full pl-9 pr-3 py-2 text-sm rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-950 text-slate-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-[#0A6670]/40"
                  />
                </div>
              </div>

              {isSignUp && (
                <div>
                  <label className="block text-xs font-medium text-slate-700 dark:text-slate-300 mb-1">
                    Mobile Number (Optional)
                  </label>
                  <div className="relative">
                    <Phone className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                    <input
                      type="tel"
                      value={mobileNumber}
                      onChange={(e) => setMobileNumber(e.target.value)}
                      placeholder="+91 98765 43210"
                      className="w-full pl-9 pr-3 py-2 text-sm rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-950 text-slate-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-[#0A6670]/40"
                    />
                  </div>
                </div>
              )}

              <div>
                <label className="block text-xs font-medium text-slate-700 dark:text-slate-300 mb-1">
                  Password
                </label>
                <div className="relative">
                  <Lock className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type={showPassword ? 'text' : 'password'}
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••"
                    className="w-full pl-9 pr-10 py-2 text-sm rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-950 text-slate-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-[#0A6670]/40"
                  />
                  <button
                    type="button"
                    onClick={() => setShowPassword((v) => !v)}
                    aria-label={showPassword ? 'Hide password' : 'Show password'}
                    className="absolute right-2.5 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 dark:hover:text-slate-200"
                  >
                    {showPassword ? <EyeOff className="w-4 h-4" /> : <Eye className="w-4 h-4" />}
                  </button>
                </div>
                {isSignUp && (
                  <p className="text-[11px] text-slate-500 dark:text-slate-400 mt-1">
                    Min 8 characters with uppercase, lowercase, and a number.
                  </p>
                )}
              </div>

              <div>
                <label className="block text-xs font-medium text-slate-700 dark:text-slate-300 mb-1">
                  Role
                </label>
                <select
                  value={rank}
                  onChange={(e) => setRank(e.target.value as AcademicRankKey | '')}
                  className="w-full px-3 py-2 text-sm rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-950 text-slate-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-[#0A6670]/40"
                >
                  <option value="">Select your role</option>
                  {ACADEMIC_RANKS.map((item) => (
                    <option key={item.key} value={item.key}>
                      {item.label}
                    </option>
                  ))}
                </select>
              </div>

              {isSignUp && (
                <>
                  <div>
                    <label className="block text-xs font-medium text-slate-700 dark:text-slate-300 mb-1">
                      Research Focus / Note (Optional)
                    </label>
                    <div className="relative">
                      <StickyNote className="w-4 h-4 text-slate-400 absolute left-3 top-2.5" />
                      <textarea
                        value={note}
                        onChange={(e) => setNote(e.target.value)}
                        rows={2}
                        placeholder="Brief research area or supervisor context"
                        className="w-full pl-9 pr-3 py-2 text-sm rounded-xl border border-slate-200 dark:border-slate-700 bg-white dark:bg-slate-950 text-slate-900 dark:text-slate-100 focus:outline-none focus:ring-2 focus:ring-[#0A6670]/40 resize-none"
                      />
                    </div>
                  </div>
                  <div className="flex items-start gap-2 rounded-xl bg-slate-50 dark:bg-slate-800/60 p-3 text-[11px] text-slate-600 dark:text-slate-300">
                    <BadgeCheck className="w-4 h-4 text-[#0A6670] dark:text-teal-400 shrink-0 mt-0.5" />
                    <span>
                      The backend server routes your request to the configured approver for your
                      selected role after email verification. Access remains blocked until approved.
                    </span>
                  </div>
                </>
              )}

              {error && (
                <div className="rounded-xl bg-rose-50 dark:bg-rose-950/40 border border-rose-200 dark:border-rose-800 px-3 py-2 text-xs font-medium text-rose-700 dark:text-rose-300">
                  {error}
                </div>
              )}

              <button
                type="submit"
                disabled={submitting}
                className="w-full flex items-center justify-center gap-2 py-2.5 px-4 rounded-xl bg-[#0A6670] text-white text-sm font-semibold hover:bg-[#08535B] disabled:opacity-60 transition-colors"
              >
                {isSignUp ? <UserPlus className="w-4 h-4" /> : <LogIn className="w-4 h-4" />}
                {submitting
                  ? isSignUp
                    ? 'Submitting Request...'
                    : 'Logging In...'
                  : isSignUp
                    ? 'Sign Up'
                    : 'Login'}
              </button>
            </form>
          )}

          {/* Demo entry divider */}
          <div className="flex items-center gap-3 my-4">
            <div className="flex-1 h-px bg-slate-200 dark:bg-slate-800" />
            <span className="text-[11px] font-semibold uppercase tracking-wider text-slate-400">
              or preview locally
            </span>
            <div className="flex-1 h-px bg-slate-200 dark:bg-slate-800" />
          </div>

          <button
            type="button"
            onClick={() => {
              setPassword('');
              setError(null);
              onEnterDemo({
                displayName: displayName.trim() || undefined,
                email: email.trim() || undefined,
                academicRank: rank || undefined,
              });
            }}
            className="w-full flex items-center justify-center gap-2 py-2.5 px-4 rounded-xl border border-slate-300 dark:border-slate-700 text-slate-800 dark:text-slate-100 text-sm font-semibold hover:bg-slate-50 dark:hover:bg-slate-800 transition-colors"
          >
            <LayoutDashboard className="w-4 h-4" />
            Enter Demo Dashboard
          </button>
          <p className="text-[11px] text-center text-slate-500 dark:text-slate-400 mt-2 leading-relaxed">
            Local demo mode uses entered details (or demo defaults) without a workspace server. It
            is not an authenticated session, does not verify your details, and grants no admin
            privileges.
          </p>
        </div>
      </div>
    </div>
  );
};
