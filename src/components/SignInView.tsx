import { useState, type FormEvent } from 'react';
import {
  BadgeCheck,
  Eye,
  EyeOff,
  Lock,
  LogIn,
  Mail,
  UserPlus,
  UserRound,
  AlertCircle,
  Boxes,
  ShieldCheck,
} from 'lucide-react';
import { ACADEMIC_RANKS, type AcademicRankKey } from '../types';

interface SignInViewProps {
  onEnterDemo: (details: {
    displayName: string;
    email: string;
    rank: AcademicRankKey;
  }) => void;
}

export function SignInView({ onEnterDemo }: SignInViewProps) {
  const [isSignUp, setIsSignUp] = useState(false);
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [selectedRank, setSelectedRank] = useState<AcademicRankKey | ''>('');
  const [errorText, setErrorText] = useState<string | null>(null);

  const handleRealSubmit = (e: FormEvent) => {
    e.preventDefault();
    if (isSignUp && !fullName.trim()) {
      setErrorText('Enter your full name.');
      return;
    }
    if (!email.trim() || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email.trim())) {
      setErrorText('Enter a valid email address.');
      return;
    }
    if (!password) {
      setErrorText('Enter your password.');
      return;
    }
    if (!selectedRank) {
      setErrorText('Please select your role.');
      return;
    }
    setErrorText(
      'Workspace server is not configured in this browser preview. Use "Enter Demo Dashboard" below to explore locally.',
    );
  };

  const handleEnterDemo = () => {
    setPassword('');
    setErrorText(null);
    onEnterDemo({
      displayName: fullName.trim(),
      email: email.trim().toLowerCase(),
      rank: selectedRank === '' ? 'other' : selectedRank,
    });
  };

  return (
    <div className="flex min-h-screen flex-col items-center justify-center bg-slate-50 px-4 py-8 dark:bg-slate-950">
      <div className="w-full max-w-[440px]">
        {/* Brand lockup */}
        <div className="mb-6 flex flex-col items-center text-center">
          <div className="mb-3.5 flex h-11 w-11 items-center justify-center rounded-xl bg-blue-700 text-white dark:bg-blue-500 dark:text-slate-950">
            <Boxes className="h-6 w-6" />
          </div>
          <h1 className="text-2xl font-bold tracking-tight text-slate-900 dark:text-slate-100">
            WTMG Workspace
          </h1>
          <p className="mt-1.5 text-sm text-slate-500 dark:text-slate-400">
            {isSignUp
              ? 'Request access with administrator approval'
              : 'Sign in with your approved workspace account'}
          </p>
        </div>

        {/* Auth Card */}
        <div className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm sm:p-6 dark:border-slate-800 dark:bg-slate-900">
          {/* Segmented switcher */}
          <div className="mb-5 grid grid-cols-2 gap-1 rounded-xl border border-slate-200 bg-slate-100 p-1 dark:border-slate-700 dark:bg-slate-800/80">
            <button
              type="button"
              onClick={() => {
                setIsSignUp(false);
                setErrorText(null);
              }}
              className={`rounded-lg py-2 text-sm transition-colors ${
                !isSignUp
                  ? 'bg-white font-bold text-slate-900 shadow-xs dark:bg-slate-900 dark:text-slate-100'
                  : 'font-medium text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              Login
            </button>
            <button
              type="button"
              onClick={() => {
                setIsSignUp(true);
                setErrorText(null);
              }}
              className={`rounded-lg py-2 text-sm transition-colors ${
                isSignUp
                  ? 'bg-white font-bold text-slate-900 shadow-xs dark:bg-slate-900 dark:text-slate-100'
                  : 'font-medium text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200'
              }`}
            >
              Sign Up
            </button>
          </div>

          <form onSubmit={handleRealSubmit} className="space-y-3.5" noValidate>
            {isSignUp && (
              <div>
                <label
                  htmlFor="wtmg-name"
                  className="mb-1 block text-xs font-semibold text-slate-700 dark:text-slate-300"
                >
                  Full Name
                </label>
                <div className="relative">
                  <UserRound className="pointer-events-none absolute top-1/2 left-3 h-4 w-4 -translate-y-1/2 text-slate-400" />
                  <input
                    id="wtmg-name"
                    type="text"
                    value={fullName}
                    onChange={(e) => setFullName(e.target.value)}
                    placeholder="Enter your full name"
                    className="w-full rounded-xl border border-slate-300 bg-white py-2.5 pr-3 pl-9 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:ring-2 focus:ring-blue-600/20 focus:outline-none dark:border-slate-700 dark:bg-slate-950 dark:text-slate-100"
                  />
                </div>
              </div>
            )}

            <div>
              <label
                htmlFor="wtmg-email"
                className="mb-1 block text-xs font-semibold text-slate-700 dark:text-slate-300"
              >
                Email Address
              </label>
              <div className="relative">
                <Mail className="pointer-events-none absolute top-1/2 left-3 h-4 w-4 -translate-y-1/2 text-slate-400" />
                <input
                  id="wtmg-email"
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="name@university.edu"
                  className="w-full rounded-xl border border-slate-300 bg-white py-2.5 pr-3 pl-9 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:ring-2 focus:ring-blue-600/20 focus:outline-none dark:border-slate-700 dark:bg-slate-950 dark:text-slate-100"
                />
              </div>
            </div>

            <div>
              <label
                htmlFor="wtmg-password"
                className="mb-1 block text-xs font-semibold text-slate-700 dark:text-slate-300"
              >
                Password
              </label>
              <div className="relative">
                <Lock className="pointer-events-none absolute top-1/2 left-3 h-4 w-4 -translate-y-1/2 text-slate-400" />
                <input
                  id="wtmg-password"
                  type={showPassword ? 'text' : 'password'}
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Enter your password"
                  className="w-full rounded-xl border border-slate-300 bg-white py-2.5 pr-10 pl-9 text-sm text-slate-900 placeholder:text-slate-400 focus:border-blue-600 focus:ring-2 focus:ring-blue-600/20 focus:outline-none dark:border-slate-700 dark:bg-slate-950 dark:text-slate-100"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword((v) => !v)}
                  aria-label={showPassword ? 'Hide password' : 'Show password'}
                  className="absolute top-1/2 right-2.5 -translate-y-1/2 rounded p-1 text-slate-400 hover:text-slate-600 dark:hover:text-slate-200"
                >
                  {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                </button>
              </div>
              {isSignUp && (
                <p className="mt-1 text-[11px] text-slate-500 dark:text-slate-400">
                  Min 8 chars with uppercase, lowercase, and a number
                </p>
              )}
            </div>

            <div>
              <label
                htmlFor="wtmg-role"
                className="mb-1 block text-xs font-semibold text-slate-700 dark:text-slate-300"
              >
                Role
              </label>
              <div className="relative">
                <BadgeCheck className="pointer-events-none absolute top-1/2 left-3 h-4 w-4 -translate-y-1/2 text-slate-400" />
                <select
                  id="wtmg-role"
                  value={selectedRank}
                  onChange={(e) => setSelectedRank(e.target.value as AcademicRankKey | '')}
                  className="w-full rounded-xl border border-slate-300 bg-white py-2.5 pr-3 pl-9 text-sm text-slate-900 focus:border-blue-600 focus:ring-2 focus:ring-blue-600/20 focus:outline-none dark:border-slate-700 dark:bg-slate-950 dark:text-slate-100"
                >
                  <option value="">Select your role</option>
                  {ACADEMIC_RANKS.map((rank) => (
                    <option key={rank.key} value={rank.key}>
                      {rank.label}
                    </option>
                  ))}
                </select>
              </div>
            </div>

            {isSignUp && (
              <div className="flex items-start gap-2 rounded-xl bg-slate-100 p-3 text-xs text-slate-600 dark:bg-slate-800/80 dark:text-slate-300">
                <ShieldCheck className="mt-0.5 h-4 w-4 shrink-0 text-blue-700 dark:text-blue-400" />
                <p>
                  New accounts require email verification and administrator approval
                  (Approve/Reject) before Dashboard access is granted.
                </p>
              </div>
            )}

            {errorText && (
              <div className="flex items-start gap-2 rounded-xl bg-red-50 p-3 text-xs font-medium text-red-700 dark:bg-red-950/50 dark:text-red-300">
                <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" />
                <p>{errorText}</p>
              </div>
            )}

            <div className="space-y-2.5 pt-2">
              <button
                type="submit"
                className="flex w-full items-center justify-center gap-2 rounded-xl bg-blue-700 px-4 py-2.5 text-sm font-semibold text-white transition-colors hover:bg-blue-800 dark:bg-blue-500 dark:text-slate-950 dark:hover:bg-blue-400"
              >
                {isSignUp ? <UserPlus className="h-4 w-4" /> : <LogIn className="h-4 w-4" />}
                {isSignUp ? 'Sign Up' : 'Login'}
              </button>

              <button
                type="button"
                onClick={() => {
                  setIsSignUp((v) => !v);
                  setErrorText(null);
                }}
                className="flex w-full items-center justify-center gap-2 rounded-xl border border-slate-300 px-4 py-2.5 text-sm font-semibold text-slate-700 transition-colors hover:bg-slate-50 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
              >
                {isSignUp ? <LogIn className="h-4 w-4" /> : <UserPlus className="h-4 w-4" />}
                {isSignUp ? 'Login' : 'Sign Up'}
              </button>
            </div>
          </form>

          {/* Local Demo Mode divider + button */}
          <div className="my-4 flex items-center gap-2.5">
            <div className="h-px flex-1 bg-slate-200 dark:bg-slate-700" />
            <span className="text-[11px] font-semibold text-slate-400 dark:text-slate-500">
              or preview locally
            </span>
            <div className="h-px flex-1 bg-slate-200 dark:bg-slate-700" />
          </div>

          <button
            type="button"
            onClick={handleEnterDemo}
            className="flex w-full items-center justify-center gap-2 rounded-xl border border-amber-300 bg-amber-50/70 px-4 py-2.5 text-sm font-semibold text-amber-800 transition-colors hover:bg-amber-100/80 dark:border-amber-700/70 dark:bg-amber-950/40 dark:text-amber-300 dark:hover:bg-amber-950/70"
          >
            <Eye className="h-4 w-4" />
            Enter Demo Dashboard
          </button>

          <p className="mt-2.5 text-center text-[11px] leading-relaxed text-slate-500 dark:text-slate-400">
            Local demo mode uses entered details (or demo defaults) without a workspace
            server. It is not an authenticated session, does not verify your details, and
            grants no admin privileges.
          </p>
        </div>
      </div>
    </div>
  );
}
