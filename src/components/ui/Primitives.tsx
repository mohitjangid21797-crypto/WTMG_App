import React from 'react';
import { Lock, AlertTriangle, CheckCircle2, Clock, CircleDot, Ban } from 'lucide-react';
import {
  AppUser,
  TASK_PRIORITY_LABELS,
  TASK_STATUS_LABELS,
  TaskPriority,
  TaskStatus,
} from '../../data/models/types';

export const SectionHeader: React.FC<{
  title: string;
  subtitle?: string;
  action?: React.ReactNode;
}> = ({ title, subtitle, action }) => (
  <div className="flex flex-wrap items-end justify-between gap-4 pb-3 border-b border-slate-200 dark:border-slate-800">
    <div>
      <h2 className="text-lg font-semibold tracking-tight text-slate-900 dark:text-slate-100">
        {title}
      </h2>
      {subtitle && (
        <p className="mt-0.5 text-sm text-slate-600 dark:text-slate-400">{subtitle}</p>
      )}
    </div>
    {action && <div className="shrink-0">{action}</div>}
  </div>
);

export const DemoNoticeBanner: React.FC<{
  title?: string;
  message: string;
  action?: React.ReactNode;
}> = ({ title = 'Workspace Notice', message, action }) => (
  <div className="flex flex-wrap items-center justify-between gap-3 px-4 py-2.5 rounded-lg border border-slate-200 dark:border-slate-800 bg-slate-100/70 dark:bg-slate-900/70 text-xs text-slate-700 dark:text-slate-300">
    <div className="flex items-center gap-2 min-w-0">
      <span className="font-semibold text-slate-900 dark:text-slate-100 whitespace-nowrap">
        {title}:
      </span>
      <span className="truncate sm:whitespace-normal">{message}</span>
    </div>
    {action && <div className="shrink-0">{action}</div>}
  </div>
);

export const EmptyState: React.FC<{
  title: string;
  description: string;
  action?: React.ReactNode;
}> = ({ title, description, action }) => (
  <div className="flex flex-col items-center justify-center text-center py-12 px-6 rounded-lg border border-dashed border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900/50">
    <h3 className="text-base font-semibold text-slate-900 dark:text-slate-100">{title}</h3>
    <p className="mt-1.5 max-w-md text-sm text-slate-600 dark:text-slate-400">{description}</p>
    {action && <div className="mt-4">{action}</div>}
  </div>
);

export const StatusLabel: React.FC<{ status: TaskStatus }> = ({ status }) => {
  const styles: Record<TaskStatus, { color: string; icon: React.ReactNode }> = {
    todo: {
      color: 'text-slate-600 dark:text-slate-400',
      icon: <CircleDot className="w-3.5 h-3.5 shrink-0" />,
    },
    in_progress: {
      color: 'text-blue-700 dark:text-blue-400',
      icon: <Clock className="w-3.5 h-3.5 shrink-0" />,
    },
    in_review: {
      color: 'text-amber-700 dark:text-amber-400',
      icon: <AlertTriangle className="w-3.5 h-3.5 shrink-0" />,
    },
    done: {
      color: 'text-emerald-700 dark:text-emerald-400',
      icon: <CheckCircle2 className="w-3.5 h-3.5 shrink-0" />,
    },
    blocked: {
      color: 'text-red-700 dark:text-red-400',
      icon: <Ban className="w-3.5 h-3.5 shrink-0" />,
    },
  };

  const current = styles[status];
  return (
    <span className={`inline-flex items-center gap-1.5 text-xs font-medium whitespace-nowrap ${current.color}`}>
      {current.icon}
      <span>{TASK_STATUS_LABELS[status]}</span>
    </span>
  );
};

export const PriorityLabel: React.FC<{ priority: TaskPriority }> = ({ priority }) => {
  const colorMap: Record<TaskPriority, string> = {
    low: 'text-slate-500 dark:text-slate-400',
    medium: 'text-slate-700 dark:text-slate-300',
    high: 'text-amber-700 dark:text-amber-400 font-medium',
    urgent: 'text-red-700 dark:text-red-400 font-semibold',
  };
  return (
    <span className={`text-xs whitespace-nowrap ${colorMap[priority]}`}>
      {TASK_PRIORITY_LABELS[priority]} priority
    </span>
  );
};

export const RestrictedIndicator: React.FC = () => (
  <span className="inline-flex items-center gap-1 text-xs font-medium text-amber-800 dark:text-amber-300 whitespace-nowrap">
    <Lock className="w-3.5 h-3.5 shrink-0" />
    <span>Restricted</span>
  </span>
);

export const UserAvatar: React.FC<{ user?: AppUser; size?: 'sm' | 'md' | 'lg' }> = ({
  user,
  size = 'sm',
}) => {
  const sizeClasses =
    size === 'lg'
      ? 'w-11 h-11 text-sm'
      : size === 'md'
        ? 'w-8 h-8 text-xs'
        : 'w-6 h-6 text-[11px]';

  if (!user) {
    return (
      <span
        className={`inline-flex items-center justify-center rounded-full bg-slate-300 dark:bg-slate-700 text-slate-700 dark:text-slate-200 font-semibold shrink-0 ${sizeClasses}`}
      >
        ?
      </span>
    );
  }

  return (
    <span
      title={user.displayName}
      style={{ backgroundColor: user.avatarColor }}
      className={`inline-flex items-center justify-center rounded-full text-white font-semibold shrink-0 ${sizeClasses}`}
    >
      {user.initials}
    </span>
  );
};
