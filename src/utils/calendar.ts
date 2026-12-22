import type { TaskStatus } from '../types';

export const WEEKDAYS_UPPER = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'] as const;
export const WEEKDAYS_TWO = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'] as const;
export const MONTH_NAMES_FULL = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
] as const;
export const MONTH_NAMES_SHORT = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
] as const;

const LIGHT_MEMBER_PALETTE = [
  '#2563EB',
  '#16A34A',
  '#7C3AED',
  '#EA580C',
  '#0D9488',
  '#E11D48',
  '#4F46E5',
  '#D97706',
  '#0284C7',
  '#059669',
];

const DARK_MEMBER_PALETTE = [
  '#60A5FA',
  '#4ADE80',
  '#A78BFA',
  '#FB923C',
  '#2DD4BF',
  '#FB7185',
  '#818CF8',
  '#FBBF24',
  '#38BDF8',
  '#34D399',
];

export function stableHash(key: string): number {
  const normalized = key.trim().toLowerCase();
  let hash = 0x811c9dc5;
  for (let i = 0; i < normalized.length; i += 1) {
    hash ^= normalized.charCodeAt(i);
    hash = (hash * 0x01000193) & 0x7fffffff;
  }
  return hash;
}

export function colorForMemberKey(key: string, isDark: boolean): string {
  const palette = isDark ? DARK_MEMBER_PALETTE : LIGHT_MEMBER_PALETTE;
  if (!key.trim()) return palette[0];
  return palette[stableHash(key) % palette.length];
}

export function statusBadgeClass(status: TaskStatus): string {
  switch (status) {
    case 'done':
      return 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-950/60 dark:text-emerald-300 dark:border-emerald-800/70';
    case 'inProgress':
      return 'bg-blue-50 text-blue-700 border-blue-200 dark:bg-blue-950/60 dark:text-blue-300 dark:border-blue-800/70';
    case 'inReview':
      return 'bg-amber-50 text-amber-700 border-amber-200 dark:bg-amber-950/60 dark:text-amber-300 dark:border-amber-800/70';
    case 'blocked':
      return 'bg-red-50 text-red-700 border-red-200 dark:bg-red-950/60 dark:text-red-300 dark:border-red-800/70';
    default:
      return 'bg-slate-100 text-slate-600 border-slate-200 dark:bg-slate-800 dark:text-slate-300 dark:border-slate-700';
  }
}

export function toDateKey(date: Date): string {
  const y = date.getFullYear();
  const m = String(date.getMonth() + 1).padStart(2, '0');
  const d = String(date.getDate()).padStart(2, '0');
  return `${y}-${m}-${d}`;
}

export function fromDateKey(key: string): Date {
  const [y, m, d] = key.split('-').map(Number);
  return new Date(y, (m || 1) - 1, d || 1);
}

export function sameDay(a: Date, b: Date): boolean {
  return (
    a.getFullYear() === b.getFullYear() &&
    a.getMonth() === b.getMonth() &&
    a.getDate() === b.getDate()
  );
}

export function sameMonth(a: Date, b: Date): boolean {
  return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth();
}

export function startOfWeekMonday(date: Date): Date {
  const d = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  const offset = (d.getDay() + 6) % 7; // Monday = 0 .. Sunday = 6
  d.setDate(d.getDate() - offset);
  return d;
}

export function startOfMonth(date: Date): Date {
  return new Date(date.getFullYear(), date.getMonth(), 1);
}

export function buildWeekDays(weekStart: Date): Date[] {
  const start = startOfWeekMonday(weekStart);
  return Array.from({ length: 7 }, (_, i) => {
    const next = new Date(start);
    next.setDate(start.getDate() + i);
    return next;
  });
}

export function buildMonthGridDays(monthAnchor: Date): Date[] {
  const first = startOfMonth(monthAnchor);
  const leadingDays = (first.getDay() + 6) % 7; // Monday = 0 .. Sunday = 6
  const daysInMonth = new Date(first.getFullYear(), first.getMonth() + 1, 0).getDate();
  const totalCells = Math.ceil((leadingDays + daysInMonth) / 7) * 7;
  return Array.from({ length: totalCells }, (_, i) => {
    return new Date(first.getFullYear(), first.getMonth(), 1 - leadingDays + i);
  });
}

export function formatReadableDate(date: Date): string {
  return `${MONTH_NAMES_SHORT[date.getMonth()]} ${date.getDate()}, ${date.getFullYear()}`;
}

export function formatWeekRange(days: Date[]): string {
  if (days.length === 0) return '';
  const first = days[0];
  const last = days[days.length - 1];
  const fm = MONTH_NAMES_SHORT[first.getMonth()];
  const lm = MONTH_NAMES_SHORT[last.getMonth()];
  if (first.getFullYear() !== last.getFullYear()) {
    return `${fm} ${first.getDate()}, ${first.getFullYear()} – ${lm} ${last.getDate()}, ${last.getFullYear()}`;
  }
  if (first.getMonth() !== last.getMonth()) {
    return `${fm} ${first.getDate()} – ${lm} ${last.getDate()}, ${first.getFullYear()}`;
  }
  return `${fm} ${first.getDate()}–${last.getDate()}, ${first.getFullYear()}`;
}

export function buildInitials(name: string): string {
  const parts = name
    .trim()
    .split(/\s+/)
    .filter(Boolean);
  if (parts.length === 0) return 'DR';
  if (parts.length === 1) return parts[0].slice(0, 2).toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
}
