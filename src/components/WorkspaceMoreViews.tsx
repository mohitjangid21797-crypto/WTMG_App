import React, { useState } from 'react';
import {
  Activity,
  ArrowLeft,
  BarChart3,
  Bell,
  Calendar,
  ChevronRight,
  CloudOff,
  Download,
  FileText,
  GanttChart,
  Lock,
  LogIn,
  Search,
  Settings,
  Shield,
  Users,
} from 'lucide-react';
import { DEMO_TODAY } from '../data/demo/demoData';
import {
  ACADEMIC_RANK_LABELS,
  ADMIN_ROLE_LABELS,
  AcademicRank,
  AdminRole,
  TASK_PRIORITY_LABELS,
  TASK_STATUS_LABELS,
  TaskPriority,
  TaskStatus,
} from '../data/models/types';
import { hasAdminRole } from '../data/visibility';
import { useAppState } from '../state/AppStateContext';
import { EmptyState, SectionHeader, UserAvatar } from './ui/Primitives';

export const MoreHubView: React.FC = () => {
  const { navigate, unreadNotificationCount } = useAppState();

  const planning = [
    {
      title: 'Calendar',
      subtitle: 'Monthly deadline grid & daily tasks',
      icon: <Calendar className="w-4 h-4 text-blue-600" />,
      route: 'calendar' as const,
    },
    {
      title: 'Timeline',
      subtitle: 'Project windows & chronological spans',
      icon: <GanttChart className="w-4 h-4 text-blue-600" />,
      route: 'timeline' as const,
    },
    {
      title: 'Search',
      subtitle: 'Find tasks, lists, projects, comments',
      icon: <Search className="w-4 h-4 text-blue-600" />,
      route: 'search' as const,
    },
    {
      title: 'Reports',
      subtitle: 'Productivity metrics, CSV & PDF demo export',
      icon: <BarChart3 className="w-4 h-4 text-blue-600" />,
      route: 'reports' as const,
    },
  ];

  const group = [
    {
      title: 'Research Team',
      subtitle: 'Profiles, academic ranks & supervisors',
      icon: <Users className="w-4 h-4 text-blue-600" />,
      route: 'team' as const,
    },
    {
      title: unreadNotificationCount > 0 ? `Notifications (${unreadNotificationCount} unread)` : 'Notifications',
      subtitle: 'Local demo inbox & preferences',
      icon: <Bell className="w-4 h-4 text-blue-600" />,
      route: 'notifications' as const,
    },
    {
      title: 'Settings',
      subtitle: 'Profile, appearance, backup placeholder',
      icon: <Settings className="w-4 h-4 text-blue-600" />,
      route: 'settings' as const,
    },
    {
      title: 'Admin Simulation',
      subtitle: 'Role-gated group configuration demos',
      icon: <Shield className="w-4 h-4 text-blue-600" />,
      route: 'admin' as const,
    },
    {
      title: 'Auth Demo Flows',
      subtitle: 'Sign in, sign up, confirmation & reset',
      icon: <LogIn className="w-4 h-4 text-blue-600" />,
      route: 'auth-demo' as const,
    },
  ];

  const renderGroup = (
    heading: string,
    items: Array<{
      title: string;
      subtitle: string;
      icon: React.ReactNode;
      route:
        | 'calendar'
        | 'timeline'
        | 'search'
        | 'reports'
        | 'team'
        | 'notifications'
        | 'settings'
        | 'admin'
        | 'auth-demo';
    }>,
  ) => (
    <div className="space-y-2">
      <div className="px-1 text-xs font-semibold text-slate-500 uppercase tracking-wide">
        {heading}
      </div>
      <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-200 dark:divide-slate-800 overflow-hidden">
        {items.map((item) => (
          <button
            key={item.title}
            type="button"
            onClick={() => navigate(item.route)}
            className="w-full text-left px-4 py-3 flex items-center gap-3 hover:bg-slate-50 dark:hover:bg-slate-800/40"
          >
            {item.icon}
            <div className="min-w-0 flex-1">
              <div className="text-sm font-semibold">{item.title}</div>
              <div className="text-xs text-slate-500 truncate">{item.subtitle}</div>
            </div>
            <ChevronRight className="w-4 h-4 text-slate-400 shrink-0" />
          </button>
        ))}
      </div>
    </div>
  );

  return (
    <div className="space-y-5 pb-16">
      {renderGroup('Planning & Insights', planning)}
      {renderGroup('Group & Preferences', group)}
    </div>
  );
};

export const CalendarTimelineView: React.FC<{ mode: 'calendar' | 'timeline' }> = ({ mode }) => {
  const { visibleTasks, visibleProjects, navigate } = useAppState();
  const [selectedDate, setSelectedDate] = useState(DEMO_TODAY);
  const days = Array.from({ length: 31 }, (_, i) => {
    const d = String(i + 1).padStart(2, '0');
    return `2026-12-${d}`;
  });

  if (mode === 'timeline') {
    return (
      <div className="space-y-4 pb-8">
        <SectionHeader
          title="Project Timeline"
          subtitle="Chronological schedules for visible research projects"
          action={
            <button
              type="button"
              onClick={() => navigate('calendar')}
              className="px-3 py-1.5 text-xs font-semibold rounded-xl border border-slate-300 dark:border-slate-700"
            >
              Calendar View
            </button>
          }
        />
        <div className="space-y-3">
          {visibleProjects.map((p) => (
            <button
              key={p.id}
              type="button"
              onClick={() => navigate('project-detail', { projectId: p.id })}
              className="w-full text-left p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2"
            >
              <div className="flex justify-between text-sm font-bold">
                <span className="truncate">{p.name}</span>
                <span className="text-blue-600 shrink-0">{p.progress}%</span>
              </div>
              <div className="text-xs text-slate-500">
                {p.startDate} → {p.dueDate} · {p.visibilityLabel}
              </div>
              <div className="h-2 rounded-full bg-slate-100 dark:bg-slate-800 overflow-hidden">
                <div className="h-full bg-blue-600" style={{ width: `${p.progress}%` }} />
              </div>
            </button>
          ))}
        </div>
      </div>
    );
  }

  const dayTasks = visibleTasks.filter((t) => t.dueDate === selectedDate);

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="December 2026"
        subtitle="Tap a day to inspect deadlines"
        action={
          <button
            type="button"
            onClick={() => navigate('timeline')}
            className="px-3 py-1.5 text-xs font-semibold rounded-xl border border-slate-300 dark:border-slate-700"
          >
            Timeline
          </button>
        }
      />
      <div className="grid grid-cols-7 gap-1 p-3 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
        {days.map((iso) => {
          const count = visibleTasks.filter((t) => t.dueDate === iso).length;
          const active = iso === selectedDate;
          return (
            <button
              key={iso}
              type="button"
              onClick={() => setSelectedDate(iso)}
              className={`py-2 rounded-xl text-center border text-xs ${
                active
                  ? 'bg-blue-600 text-white border-blue-600'
                  : 'border-transparent hover:bg-slate-100 dark:hover:bg-slate-800'
              }`}
            >
              <div className="font-semibold">{iso.slice(-2)}</div>
              {count > 0 && (
                <div className={`text-[10px] ${active ? 'text-blue-100' : 'text-blue-600'}`}>
                  • {count}
                </div>
              )}
            </button>
          );
        })}
      </div>

      <SectionHeader title={`Deadlines on ${selectedDate}`} />
      {dayTasks.length === 0 ? (
        <EmptyState title="No tasks due" description="Select another highlighted date." />
      ) : (
        <div className="space-y-2">
          {dayTasks.map((t) => (
            <button
              key={t.id}
              type="button"
              onClick={() => navigate('task-detail', { taskId: t.id })}
              className="w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-center justify-between gap-2"
            >
              <span className="text-sm font-medium truncate">{t.title}</span>
              <span className="text-xs text-slate-500 shrink-0">{TASK_STATUS_LABELS[t.status]}</span>
            </button>
          ))}
        </div>
      )}
    </div>
  );
};

export const TeamView: React.FC = () => {
  const { users, usersById, visibleTasks, navigate } = useAppState();
  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Team & Academic Hierarchy"
        subtitle="7 academic ranks, separate admin badges, and supervisor links"
      />
      <div className="space-y-2.5">
        {users.map((u) => {
          const count = visibleTasks.filter((t) => t.assigneeIds.includes(u.id)).length;
          return (
            <button
              key={u.id}
              type="button"
              onClick={() => navigate('profile', { userId: u.id })}
              className="w-full text-left p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-start gap-3 hover:border-blue-400"
            >
              <UserAvatar user={u} size="md" />
              <div className="min-w-0 flex-1 space-y-1">
                <div className="flex items-center justify-between gap-2">
                  <span className="font-bold text-sm truncate">{u.displayName}</span>
                  <span className="text-xs font-semibold text-blue-600 shrink-0">
                    {count} visible
                  </span>
                </div>
                <div className="text-xs text-slate-600 dark:text-slate-400">
                  {ACADEMIC_RANK_LABELS[u.academicRank]}
                  {u.adminRoles.length > 0 &&
                    ` · Admin: ${u.adminRoles.map((r) => ADMIN_ROLE_LABELS[r]).join(', ')}`}
                </div>
                <p className="text-xs text-slate-500">{u.researchFocus}</p>
                {u.supervisorIds.length > 0 && (
                  <p className="text-[11px] text-slate-500">
                    Supervisor:{' '}
                    {u.supervisorIds.map((id) => usersById[id]?.displayName ?? id).join(', ')}
                  </p>
                )}
              </div>
            </button>
          );
        })}
      </div>
    </div>
  );
};

export const ProfileView: React.FC = () => {
  const { routeParams, usersById, currentUser, visibleLists, visibleTasks, navigate } =
    useAppState();
  const profileUser = (routeParams.userId && usersById[routeParams.userId]) || currentUser;
  const lists = visibleLists.filter((l) => l.ownerId === profileUser.id);
  const tasks = visibleTasks.filter(
    (t) => t.ownerId === profileUser.id || t.assigneeIds.includes(profileUser.id),
  );

  return (
    <div className="space-y-4 pb-8">
      <button
        type="button"
        onClick={() => navigate('team')}
        className="inline-flex items-center gap-1 text-xs font-semibold text-blue-600"
      >
        <ArrowLeft className="w-3.5 h-3.5" /> Team
      </button>
      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-center gap-3.5">
        <UserAvatar user={profileUser} size="lg" />
        <div className="min-w-0">
          <h2 className="text-base font-bold truncate">{profileUser.displayName}</h2>
          <p className="text-xs text-slate-500 truncate">
            {ACADEMIC_RANK_LABELS[profileUser.academicRank]} · {profileUser.emailPlaceholder}
          </p>
          <p className="mt-1 text-xs text-slate-600 dark:text-slate-300">
            {profileUser.researchFocus}
          </p>
        </div>
      </div>
      <SectionHeader
        title={`Visible Lists (${lists.length}) & Tasks (${tasks.length})`}
        subtitle="Private personal lists and restricted tasks stay hidden."
      />
      <div className="space-y-2">
        {tasks.map((t) => (
          <button
            key={t.id}
            type="button"
            onClick={() => navigate('task-detail', { taskId: t.id })}
            className="w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-xs font-semibold"
          >
            {t.title} · <span className="font-normal text-slate-500">{TASK_STATUS_LABELS[t.status]}</span>
          </button>
        ))}
      </div>
    </div>
  );
};

export const ReportsView: React.FC = () => {
  const { visibleTasks, visibleProjects, categories, currentUser, groupDetails, showToast } =
    useAppState();
  const [exportPreview, setExportPreview] = useState<'none' | 'csv' | 'pdf'>('none');

  const total = visibleTasks.length;
  const done = visibleTasks.filter((t) => t.status === 'done').length;
  const overdue = visibleTasks.filter(
    (t) => t.dueDate < DEMO_TODAY && t.status !== 'done',
  ).length;
  const pendingReviews = visibleTasks.filter((t) => t.reviewDecision === 'pending').length;
  const completionRate = total === 0 ? 0 : Math.round((done / total) * 100);
  const avgTaskProgress =
    total === 0
      ? 0
      : Math.round(visibleTasks.reduce((sum, t) => sum + t.progress, 0) / total);
  const totalSubtasks = visibleTasks.reduce((sum, t) => sum + t.subtasks.length, 0);
  const doneSubtasks = visibleTasks.reduce(
    (sum, t) => sum + t.subtasks.filter((s) => s.completed).length,
    0,
  );
  const avgProjectProgress =
    visibleProjects.length === 0
      ? 0
      : Math.round(
          visibleProjects.reduce((sum, p) => sum + p.progress, 0) / visibleProjects.length,
        );

  const pdfFileName = `WTMG_Research_Productivity_${DEMO_TODAY}.pdf`;

  const csv = [
    'id,title,status,priority,dueDate,progress,restricted',
    ...visibleTasks.map(
      (t) =>
        `"${t.id}","${t.title.replace(/"/g, '""')}","${t.status}","${t.priority}","${t.dueDate}",${t.progress},${t.restricted}`,
    ),
  ].join('\n');

  const formattedPdfSummary = [
    'WTMG — RESEARCH PRODUCTIVITY REPORT (SIMULATED PDF DEMO)',
    `Group: ${groupDetails.groupName}`,
    `Prepared for: ${currentUser.displayName} (${ACADEMIC_RANK_LABELS[currentUser.academicRank]})`,
    `Reference Date: ${DEMO_TODAY}`,
    '',
    `Completion Rate: ${completionRate}% (${done}/${total} tasks)`,
    `Average Task Progress: ${avgTaskProgress}%`,
    `Subtasks Completed: ${doneSubtasks}/${totalSubtasks}`,
    `Overdue Tasks: ${overdue} · Pending Reviews: ${pendingReviews}`,
    `Visible Projects Avg Progress: ${avgProjectProgress}% (${visibleProjects.length} projects)`,
  ].join('\n');

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Reports & Export Previews"
        subtitle="Computed only from visible demo tasks"
      />
      <div className="flex flex-wrap gap-2">
        <button
          type="button"
          onClick={() => setExportPreview((v) => (v === 'csv' ? 'none' : 'csv'))}
          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        >
          <Download className="w-3.5 h-3.5" />{' '}
          {exportPreview === 'csv' ? 'Hide CSV' : 'CSV Preview'}
        </button>
        <button
          type="button"
          onClick={() => setExportPreview((v) => (v === 'pdf' ? 'none' : 'pdf'))}
          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold bg-blue-600 text-white hover:bg-blue-700"
        >
          <FileText className="w-3.5 h-3.5" />{' '}
          {exportPreview === 'pdf' ? 'Hide PDF' : 'Export PDF (Demo)'}
        </button>
      </div>

      <div className="grid grid-cols-2 gap-2.5">
        <div className="p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
          <div className="text-2xl font-bold">{total}</div>
          <div className="text-xs text-slate-500">Visible Tasks</div>
        </div>
        <div className="p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
          <div className="text-2xl font-bold text-emerald-600">{completionRate}%</div>
          <div className="text-xs text-slate-500">Completion Rate</div>
        </div>
        <div className="p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
          <div className="text-2xl font-bold text-red-600">{overdue}</div>
          <div className="text-xs text-slate-500">Overdue</div>
        </div>
        <div className="p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
          <div className="text-2xl font-bold text-amber-600">{avgTaskProgress}%</div>
          <div className="text-xs text-slate-500">Avg Progress</div>
        </div>
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2.5">
        {(Object.keys(TASK_STATUS_LABELS) as TaskStatus[]).map((s) => {
          const count = visibleTasks.filter((t) => t.status === s).length;
          const pct = total === 0 ? 0 : Math.round((count / total) * 100);
          return (
            <div key={s} className="space-y-1">
              <div className="flex justify-between text-xs">
                <span>{TASK_STATUS_LABELS[s]}</span>
                <span>{count}</span>
              </div>
              <div className="h-2 rounded-full bg-slate-100 dark:bg-slate-800 overflow-hidden">
                <div className="h-full bg-blue-600" style={{ width: `${pct}%` }} />
              </div>
            </div>
          );
        })}
      </div>

      {exportPreview === 'pdf' && (
        <div className="p-4 rounded-2xl border border-slate-300 bg-white text-slate-900 space-y-3 shadow-sm">
          <div className="flex items-start justify-between gap-2 border-b border-slate-200 pb-2.5">
            <div>
              <div className="text-xs font-extrabold tracking-wide text-blue-900">
                RESEARCH PRODUCTIVITY REPORT
              </div>
              <div className="text-[11px] font-semibold text-slate-700">{groupDetails.groupName}</div>
              <div className="text-[11px] text-slate-500 mt-0.5">
                {currentUser.displayName} ({ACADEMIC_RANK_LABELS[currentUser.academicRank]}) ·{' '}
                {DEMO_TODAY}
              </div>
            </div>
            <span className="px-2 py-0.5 rounded text-[10px] font-bold bg-blue-50 text-blue-700 border border-blue-200 shrink-0">
              DEMO PDF
            </span>
          </div>

          <div className="grid grid-cols-2 gap-2">
            <div className="p-2.5 rounded-xl bg-slate-50 border border-slate-200">
              <div className="text-[10px] font-medium text-slate-500">Completion Rate</div>
              <div className="text-xs font-bold text-slate-900">
                {completionRate}% ({done}/{total})
              </div>
            </div>
            <div className="p-2.5 rounded-xl bg-slate-50 border border-slate-200">
              <div className="text-[10px] font-medium text-slate-500">Avg Task Progress</div>
              <div className="text-xs font-bold text-slate-900">{avgTaskProgress}%</div>
            </div>
            <div className="p-2.5 rounded-xl bg-slate-50 border border-slate-200">
              <div className="text-[10px] font-medium text-slate-500">Subtasks Done</div>
              <div className="text-xs font-bold text-slate-900">
                {doneSubtasks} / {totalSubtasks}
              </div>
            </div>
            <div className="p-2.5 rounded-xl bg-slate-50 border border-slate-200">
              <div className="text-[10px] font-medium text-slate-500">Projects Avg Progress</div>
              <div className="text-xs font-bold text-slate-900">
                {avgProjectProgress}% ({visibleProjects.length})
              </div>
            </div>
          </div>

          <div className="space-y-2 text-xs">
            <div className="font-bold text-slate-800">Priority Breakdown</div>
            {(Object.keys(TASK_PRIORITY_LABELS) as TaskPriority[]).map((p) => {
              const count = visibleTasks.filter((t) => t.priority === p).length;
              return (
                <div key={p} className="flex justify-between text-slate-700">
                  <span>{TASK_PRIORITY_LABELS[p]}</span>
                  <span className="font-semibold">{count} tasks</span>
                </div>
              );
            })}
            <div className="font-bold text-slate-800 pt-1">Category Completion</div>
            {categories.map((cat) => {
              const catTasks = visibleTasks.filter((t) => t.categoryId === cat.id);
              const catDone = catTasks.filter((t) => t.status === 'done').length;
              return (
                <div key={cat.id} className="flex justify-between text-slate-700">
                  <span>{cat.name}</span>
                  <span className="font-semibold">
                    {catDone} / {catTasks.length} done
                  </span>
                </div>
              );
            })}
          </div>

          <div className="pt-2 border-t border-slate-200 space-y-2 text-[11px]">
            <div className="text-slate-500">
              Simulated export: {pdfFileName} (File saving not connected in frontend demo)
            </div>
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => {
                  navigator.clipboard?.writeText(formattedPdfSummary);
                  showToast('Copied formatted report summary');
                }}
                className="flex-1 py-2 rounded-xl border border-slate-300 text-slate-700 font-semibold"
              >
                Copy Summary
              </button>
              <button
                type="button"
                onClick={() => {
                  setExportPreview('none');
                  showToast(`Simulated PDF export ready: ${pdfFileName} (Demo only)`);
                }}
                className="flex-1 py-2 rounded-xl bg-blue-600 text-white font-semibold"
              >
                Simulate Save PDF
              </button>
            </div>
          </div>
        </div>
      )}

      {exportPreview === 'csv' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-slate-900 text-slate-100 space-y-2">
          <div className="flex justify-between items-center text-xs">
            <span>Demo CSV Preview (File download not connected)</span>
            <button
              type="button"
              onClick={() => {
                navigator.clipboard?.writeText(csv);
                showToast('Copied CSV preview to clipboard');
              }}
              className="px-2.5 py-1 rounded-lg bg-blue-600 text-white"
            >
              Copy CSV
            </button>
          </div>
          <pre className="text-[11px] overflow-x-auto whitespace-pre-wrap">{csv}</pre>
        </div>
      )}
    </div>
  );
};

export const NotificationsView: React.FC = () => {
  const { notifications, markNotificationRead, markAllNotificationsRead, navigate } = useAppState();
  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Notifications"
        subtitle="Local demo inbox only — push alerts not connected."
        action={
          <div className="flex gap-1.5">
            <button
              type="button"
              onClick={markAllNotificationsRead}
              className="px-2.5 py-1 text-xs rounded-xl border border-slate-300 dark:border-slate-700"
            >
              Mark all
            </button>
            <button
              type="button"
              onClick={() => navigate('notification-settings')}
              className="px-2.5 py-1 text-xs rounded-xl border border-slate-300 dark:border-slate-700"
            >
              Prefs
            </button>
          </div>
        }
      />
      <div className="space-y-2.5">
        {notifications.map((n) => (
          <button
            key={n.id}
            type="button"
            onClick={() => {
              markNotificationRead(n.id);
              if (n.targetType === 'task' && n.targetId) {
                navigate('task-detail', { taskId: n.targetId });
              }
            }}
            className={`w-full text-left p-3.5 rounded-2xl border ${
              n.read
                ? 'border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900'
                : 'border-blue-300 dark:border-blue-800 bg-blue-50/50 dark:bg-blue-950/20'
            }`}
          >
            <div className="flex items-center justify-between gap-2">
              <span className="text-sm font-semibold">{n.title}</span>
              <span className="text-[11px] text-slate-500 shrink-0">{n.timestamp}</span>
            </div>
            <p className="mt-1 text-xs text-slate-600 dark:text-slate-400">{n.message}</p>
          </button>
        ))}
      </div>
    </div>
  );
};

export const NotificationSettingsView: React.FC = () => {
  const { notificationPrefs, updateNotificationPrefs, navigate } = useAppState();
  return (
    <div className="space-y-4 pb-8">
      <button
        type="button"
        onClick={() => navigate('notifications')}
        className="inline-flex items-center gap-1 text-xs font-semibold text-blue-600"
      >
        <ArrowLeft className="w-3.5 h-3.5" /> Notifications
      </button>
      <SectionHeader
        title="Notification Settings"
        subtitle="Not connected in this frontend demo — saved locally only."
      />
      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        {(
          [
            ['assignments', 'Task assignments'],
            ['reviews', 'Review requests'],
            ['deadlines', 'Deadline reminders'],
            ['comments', 'Comments & mentions'],
            [
              'quietHoursEnabled',
              `Quiet hours (${notificationPrefs.quietHoursStart} – ${notificationPrefs.quietHoursEnd})`,
            ],
            ['hideDetailsOnLockScreen', 'Hide restricted details on lock screen'],
          ] as const
        ).map(([key, label]) => (
          <label key={key} className="flex items-center justify-between gap-3 text-xs cursor-pointer">
            <span>{label}</span>
            <input
              type="checkbox"
              checked={Boolean(notificationPrefs[key])}
              onChange={(e) => updateNotificationPrefs({ [key]: e.target.checked })}
            />
          </label>
        ))}
      </div>
    </div>
  );
};

export const SettingsView: React.FC = () => {
  const {
    currentUser,
    darkMode,
    toggleDarkMode,
    placeholderServerUrl,
    setPlaceholderServerUrl,
    updateCurrentUserProfile,
    resetDemoState,
    navigate,
    showToast,
  } = useAppState();
  const [name, setName] = useState(currentUser.displayName);
  const [focus, setFocus] = useState(currentUser.researchFocus);

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Settings"
        subtitle="Full Flutter Android codebase lives in lib/."
      />

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="flex items-center justify-between">
          <div>
            <div className="text-sm font-semibold">Appearance</div>
            <div className="text-xs text-slate-500">{darkMode ? 'Dark theme' : 'Light theme'}</div>
          </div>
          <button
            type="button"
            onClick={toggleDarkMode}
            className="px-3 py-1.5 text-xs font-semibold rounded-xl border border-slate-300 dark:border-slate-700"
          >
            Switch to {darkMode ? 'Light' : 'Dark'}
          </button>
        </div>
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2.5">
        <div className="text-sm font-semibold">Local Demo Profile</div>
        <input
          type="text"
          value={name}
          onChange={(e) => setName(e.target.value)}
          className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
          placeholder="Display name"
        />
        <input
          type="text"
          value={focus}
          onChange={(e) => setFocus(e.target.value)}
          className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
          placeholder="Research focus"
        />
        <button
          type="button"
          onClick={() => updateCurrentUserProfile({ displayName: name, researchFocus: focus })}
          className="w-full py-2 text-xs font-semibold rounded-xl bg-blue-600 text-white"
        >
          Save Demo Profile
        </button>
      </div>

      <div className="p-4 rounded-2xl border border-amber-300/70 dark:border-amber-800 bg-amber-50/60 dark:bg-amber-950/20 space-y-2 text-xs">
        <div className="font-bold flex items-center gap-1.5">
          <CloudOff className="w-4 h-4 text-amber-700 dark:text-amber-300" /> Backup & Sync — Not
          connected in this frontend demo
        </div>
        <input
          type="text"
          value={placeholderServerUrl}
          onChange={(e) => setPlaceholderServerUrl(e.target.value)}
          className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        />
        <button
          type="button"
          onClick={() => showToast('Saved placeholder URL locally. Sync is not connected.')}
          className="px-3 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900 font-semibold"
        >
          Save Placeholder
        </button>
      </div>

      <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-200 dark:divide-slate-800 overflow-hidden">
        <button
          type="button"
          onClick={() => navigate('notification-settings')}
          className="w-full text-left px-4 py-3 text-xs font-semibold flex items-center justify-between"
        >
          <span>Notification Preferences</span>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>
        <button
          type="button"
          onClick={() => navigate('admin')}
          className="w-full text-left px-4 py-3 text-xs font-semibold flex items-center justify-between"
        >
          <span>Admin Simulation</span>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>
        <button
          type="button"
          onClick={() => navigate('auth-demo')}
          className="w-full text-left px-4 py-3 text-xs font-semibold flex items-center justify-between"
        >
          <span>Auth Presentation Flows</span>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>
        <button
          type="button"
          onClick={resetDemoState}
          className="w-full text-left px-4 py-3 text-xs font-bold text-red-600"
        >
          Reset All Demo Data
        </button>
      </div>
    </div>
  );
};

export const AdminView: React.FC = () => {
  const {
    currentUser,
    users,
    approvals,
    resolveApproval,
    updateMemberRoleAndRank,
    categories,
    addCategory,
    groupDetails,
    updateGroupDetails,
    releases,
    visibleTasks,
    toggleSimulatedAdminRole,
    showToast,
  } = useAppState();
  const [section, setSection] = useState<
    'approvals' | 'people' | 'categories' | 'group' | 'backups' | 'releases' | 'status'
  >('approvals');
  const [catName, setCatName] = useState('');
  const [groupNameInput, setGroupNameInput] = useState(groupDetails.groupName);

  const isOwner = hasAdminRole(currentUser, AdminRole.Owner);
  const isDev = hasAdminRole(currentUser, AdminRole.Developer);
  const isCatAdmin = hasAdminRole(currentUser, AdminRole.CategoryAdmin) || isOwner;

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Admin Simulation"
        subtitle="Simulated client-side role preview only. Does not expose private or restricted work."
      />

      <div className="flex flex-wrap gap-1.5">
        {([AdminRole.Owner, AdminRole.Developer, AdminRole.CategoryAdmin] as const).map((role) => {
          const active = hasAdminRole(currentUser, role);
          return (
            <button
              key={role}
              type="button"
              onClick={() => toggleSimulatedAdminRole(role)}
              className={`px-3 py-1.5 rounded-xl text-xs font-semibold border ${
                active
                  ? 'bg-indigo-600 text-white border-indigo-600'
                  : 'border-slate-300 dark:border-slate-700'
              }`}
            >
              {ADMIN_ROLE_LABELS[role]}
            </button>
          );
        })}
      </div>

      <div className="flex gap-1.5 overflow-x-auto pb-1">
        {(
          [
            ['approvals', 'Approvals'],
            ['people', 'People & Roles'],
            ['categories', 'Categories'],
            ['group', 'Group Details'],
            ['backups', 'Backups'],
            ['releases', 'Releases'],
            ['status', 'System Status'],
          ] as const
        ).map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setSection(id)}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold whitespace-nowrap border ${
              section === id
                ? 'bg-blue-600 text-white border-blue-600'
                : 'bg-white dark:bg-slate-900 border-slate-200 dark:border-slate-800'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {section === 'approvals' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
          {!isOwner ? (
            <p className="text-xs text-slate-500">
              Enable simulated Owner role above to manage onboarding approvals.
            </p>
          ) : (
            approvals.map((a) => (
              <div key={a.id} className="p-3 rounded-xl bg-slate-50 dark:bg-slate-800/50 space-y-1.5">
                <div className="flex justify-between text-xs font-bold">
                  <span>{a.displayName}</span>
                  <span>{a.status}</span>
                </div>
                <p className="text-xs text-slate-500">
                  {ACADEMIC_RANK_LABELS[a.requestedRank]} · {a.note}
                </p>
                {a.status === 'pending' && (
                  <div className="flex gap-2">
                    <button
                      type="button"
                      onClick={() => resolveApproval(a.id, 'approved')}
                      className="px-3 py-1 text-xs font-semibold rounded-lg bg-blue-600 text-white"
                    >
                      Approve
                    </button>
                    <button
                      type="button"
                      onClick={() => resolveApproval(a.id, 'declined')}
                      className="px-3 py-1 text-xs rounded-lg border border-slate-300 dark:border-slate-700"
                    >
                      Decline
                    </button>
                  </div>
                )}
              </div>
            ))
          )}
        </div>
      )}

      {section === 'people' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2.5">
          {!isOwner ? (
            <p className="text-xs text-slate-500">
              Enable simulated Owner role above to edit member ranks and admin roles.
            </p>
          ) : (
            users.map((u) => (
              <div
                key={u.id}
                className="p-3 rounded-xl bg-slate-50 dark:bg-slate-800/50 space-y-2 text-xs"
              >
                <div className="font-bold">{u.displayName}</div>
                <select
                  value={u.academicRank}
                  onChange={(e) =>
                    updateMemberRoleAndRank(
                      u.id,
                      e.target.value as AcademicRank,
                      u.adminRoles,
                    )
                  }
                  className="w-full px-2.5 py-1.5 rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
                >
                  {(Object.keys(ACADEMIC_RANK_LABELS) as AcademicRank[]).map((r) => (
                    <option key={r} value={r}>
                      {ACADEMIC_RANK_LABELS[r]}
                    </option>
                  ))}
                </select>
              </div>
            ))
          )}
        </div>
      )}

      {section === 'categories' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
          {!isCatAdmin ? (
            <p className="text-xs text-slate-500">
              Enable Category admin or Owner role to edit shared categories.
            </p>
          ) : (
            <>
              <div className="flex gap-2">
                <input
                  type="text"
                  value={catName}
                  onChange={(e) => setCatName(e.target.value)}
                  placeholder="New category..."
                  className="flex-1 px-3 py-1.5 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
                />
                <button
                  type="button"
                  onClick={() => {
                    if (!catName.trim()) return;
                    addCategory({
                      name: catName.trim(),
                      iconLabel: 'modeling',
                      displayColor: '#0F766E',
                      description: 'Added in local demo.',
                    });
                    setCatName('');
                  }}
                  className="px-3 py-1.5 text-xs font-semibold rounded-xl bg-blue-600 text-white"
                >
                  Add
                </button>
              </div>
              <div className="flex flex-wrap gap-1.5">
                {categories.map((c) => (
                  <span
                    key={c.id}
                    className="px-2.5 py-1 rounded-lg text-xs bg-slate-100 dark:bg-slate-800"
                  >
                    {c.name}
                  </span>
                ))}
              </div>
            </>
          )}
        </div>
      )}

      {section === 'group' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3 text-xs">
          {!isOwner ? (
            <p className="text-slate-500">Enable Owner role to edit group policy details.</p>
          ) : (
            <>
              <input
                type="text"
                value={groupNameInput}
                onChange={(e) => setGroupNameInput(e.target.value)}
                className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
              />
              <p className="text-slate-500">{groupDetails.policySummary}</p>
              <button
                type="button"
                onClick={() => updateGroupDetails({ groupName: groupNameInput })}
                className="px-3 py-1.5 rounded-xl bg-blue-600 text-white font-semibold"
              >
                Save Group Name
              </button>
            </>
          )}
        </div>
      )}

      {section === 'backups' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2 text-xs">
          <div className="font-bold flex items-center gap-1.5">
            <CloudOff className="w-4 h-4 text-amber-600" /> Group Backups — Not connected in this
            frontend demo
          </div>
          <p className="text-slate-500">
            PostgreSQL backups require the future WTMG backend integration.
          </p>
          <button
            type="button"
            onClick={() => showToast('Group backups are not connected in this frontend demo.')}
            className="px-3 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 font-semibold"
          >
            Trigger Snapshot (Demo)
          </button>
        </div>
      )}

      {section === 'releases' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2.5 text-xs">
          {!isDev ? (
            <p className="text-slate-500">Enable Developer role to inspect release notes.</p>
          ) : (
            releases.map((r) => (
              <div key={r.version} className="p-3 rounded-xl bg-slate-50 dark:bg-slate-800/50">
                <div className="font-bold">
                  v{r.version} ({r.channel}) · {r.releasedAt}
                </div>
                <ul className="mt-1 list-disc list-inside text-slate-500">
                  {r.notes.map((n) => (
                    <li key={n}>{n}</li>
                  ))}
                </ul>
              </div>
            ))
          )}
        </div>
      )}

      {section === 'status' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2 text-xs">
          {!isDev ? (
            <p className="text-slate-500">Enable Developer role to view diagnostics.</p>
          ) : (
            <>
              <div className="font-bold flex items-center gap-1.5">
                <Activity className="w-4 h-4 text-emerald-600" /> Local Demo Diagnostics
              </div>
              <div>Visible tasks in active view: {visibleTasks.length}</div>
              <div>Backend API / PostgreSQL: Not connected in this frontend demo</div>
            </>
          )}
        </div>
      )}
    </div>
  );
};

export const AuthDemoView: React.FC = () => {
  const { navigate, showToast } = useAppState();
  const [tab, setTab] = useState<
    'sign-in' | 'sign-up' | 'confirm-email' | 'reset-password' | 'pending-approval'
  >('sign-in');
  const [rank, setRank] = useState<AcademicRank>(AcademicRank.PhD);

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Authentication Presentation"
        subtitle="Frontend demonstration only — no credentials are collected or transmitted."
      />
      <div className="flex flex-wrap gap-1.5">
        {(
          [
            ['sign-in', 'Sign in'],
            ['sign-up', 'Sign up'],
            ['confirm-email', 'Confirm email'],
            ['reset-password', 'Reset password'],
            ['pending-approval', 'Pending approval'],
          ] as const
        ).map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setTab(id)}
            className={`px-2.5 py-1 rounded-xl text-xs font-semibold border ${
              tab === id
                ? 'bg-blue-600 text-white border-blue-600'
                : 'border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3 text-xs">
        {tab === 'sign-in' && (
          <>
            <div className="text-sm font-bold">Sign In (Demo Only)</div>
            <input
              type="text"
              readOnly
              value="priya.kulkarni@wtmg-demo.edu"
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-slate-50 dark:bg-slate-800/40"
            />
            <button
              type="button"
              onClick={() => navigate('home')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Continue to Demo Workspace
            </button>
          </>
        )}

        {tab === 'sign-up' && (
          <>
            <div className="text-sm font-bold">Request Membership (Demo)</div>
            <input
              type="text"
              placeholder="Full name (demo)"
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <select
              value={rank}
              onChange={(e) => setRank(e.target.value as AcademicRank)}
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
            >
              {(Object.keys(ACADEMIC_RANK_LABELS) as AcademicRank[]).map((r) => (
                <option key={r} value={r}>
                  {ACADEMIC_RANK_LABELS[r]}
                </option>
              ))}
            </select>
            <button
              type="button"
              onClick={() => setTab('confirm-email')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Submit Demo Request
            </button>
          </>
        )}

        {tab === 'confirm-email' && (
          <>
            <div className="text-sm font-bold">Confirm Academic Email (Demo)</div>
            <p className="text-slate-500">
              In production, a verification link confirms institutional email before awaiting Group
              Head approval.
            </p>
            <button
              type="button"
              onClick={() => setTab('pending-approval')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Simulate Verified Email
            </button>
          </>
        )}

        {tab === 'reset-password' && (
          <>
            <div className="text-sm font-bold">Reset Password (Demo)</div>
            <p className="text-slate-500">No password reset emails are sent in this frontend demo.</p>
            <button
              type="button"
              onClick={() => showToast('Password reset email is not connected in this frontend demo.')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Simulate Reset Notice
            </button>
          </>
        )}

        {tab === 'pending-approval' && (
          <>
            <div className="text-sm font-bold">Pending Group Approval (Demo)</div>
            <p className="text-slate-500">
              Your simulated request is awaiting Owner approval in Admin → Approvals.
            </p>
            <button
              type="button"
              onClick={() => navigate('home')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Return to Demo Workspace
            </button>
          </>
        )}
      </div>
    </div>
  );
};

export const NavIcons = { Bell, Calendar, Lock, Settings, Users };
