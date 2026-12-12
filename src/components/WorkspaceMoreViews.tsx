import React, { useState } from 'react';
import {
  Bell,
  Calendar,
  Download,
  Lock,
  Settings,
  Shield,
  Users,
} from 'lucide-react';
import { DEMO_TODAY } from '../data/demo/demoData';
import {
  ACADEMIC_RANK_LABELS,
  ADMIN_ROLE_LABELS,
  AdminRole,
  TASK_STATUS_LABELS,
  TaskStatus,
} from '../data/models/types';
import { hasAdminRole } from '../data/visibility';
import { useAppState } from '../state/AppStateContext';
import { EmptyState, SectionHeader, UserAvatar } from './ui/Primitives';

export const CalendarTimelineView: React.FC<{ mode: 'calendar' | 'timeline' }> = ({ mode }) => {
  const { visibleTasks, visibleProjects, navigate } = useAppState();
  const [selectedDate, setSelectedDate] = useState(DEMO_TODAY);
  const days = Array.from({ length: 31 }, (_, i) => {
    const d = String(i + 1).padStart(2, '0');
    return `2026-12-${d}`;
  });

  if (mode === 'timeline') {
    return (
      <div className="space-y-4">
        <SectionHeader
          title="Project Timeline"
          subtitle="Chronological schedules for visible research projects"
          action={
            <button
              type="button"
              onClick={() => navigate('calendar')}
              className="px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-300 dark:border-slate-700"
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
              className="w-full text-left p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2"
            >
              <div className="flex justify-between text-sm font-semibold">
                <span>{p.name}</span>
                <span className="text-blue-600">{p.progress}%</span>
              </div>
              <div className="text-xs text-slate-500">
                {p.startDate} → {p.dueDate} · {p.visibilityLabel}
              </div>
              <div className="h-2.5 rounded-full bg-slate-200 dark:bg-slate-800 overflow-hidden">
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
    <div className="space-y-4">
      <SectionHeader
        title="Calendar — December 2026"
        subtitle="Select a date to view deadlines"
        action={
          <button
            type="button"
            onClick={() => navigate('timeline')}
            className="px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-300 dark:border-slate-700"
          >
            Project Timeline
          </button>
        }
      />
      <div className="grid grid-cols-7 gap-1.5 p-3 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
        {days.map((iso) => {
          const count = visibleTasks.filter((t) => t.dueDate === iso).length;
          const active = iso === selectedDate;
          return (
            <button
              key={iso}
              type="button"
              onClick={() => setSelectedDate(iso)}
              className={`p-2 rounded-lg text-center border text-xs ${
                active
                  ? 'bg-blue-600 text-white border-blue-600'
                  : 'border-transparent hover:bg-slate-100 dark:hover:bg-slate-800'
              }`}
            >
              <div className="font-semibold">{iso.slice(-2)}</div>
              {count > 0 && (
                <div className={`text-[10px] ${active ? 'text-blue-100' : 'text-blue-600'}`}>
                  {count} due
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
              className="w-full text-left p-3.5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-center justify-between"
            >
              <span className="text-sm font-medium">{t.title}</span>
              <span className="text-xs text-slate-500">{TASK_STATUS_LABELS[t.status]}</span>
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
    <div className="space-y-4">
      <SectionHeader
        title="Team & Academic Hierarchy"
        subtitle="Academic ranks, separate admin badges, and supervisor links"
      />
      <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
        {users.map((u) => {
          const count = visibleTasks.filter((t) => t.assigneeIds.includes(u.id)).length;
          return (
            <button
              key={u.id}
              type="button"
              onClick={() => navigate('profile', { userId: u.id })}
              className="text-left p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-start gap-3 hover:border-blue-400"
            >
              <UserAvatar user={u} size="md" />
              <div className="min-w-0 flex-1 space-y-1">
                <div className="flex items-center justify-between gap-2">
                  <span className="font-semibold text-sm">{u.displayName}</span>
                  <span className="text-xs text-blue-600">{count} visible</span>
                </div>
                <div className="text-xs text-slate-600 dark:text-slate-400">
                  {ACADEMIC_RANK_LABELS[u.academicRank]}
                  {u.adminRoles.length > 0 &&
                    ` · Admin: ${u.adminRoles.map((r) => ADMIN_ROLE_LABELS[r]).join(', ')}`}
                </div>
                <p className="text-xs text-slate-500">{u.researchFocus}</p>
                {u.supervisorIds.length > 0 && (
                  <p className="text-[11px] text-slate-500">
                    Supervisor: {u.supervisorIds.map((id) => usersById[id]?.displayName ?? id).join(', ')}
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
    <div className="space-y-5">
      <button
        type="button"
        onClick={() => navigate('team')}
        className="text-xs font-medium text-blue-600 hover:underline"
      >
        ← Back to Team
      </button>
      <div className="p-5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-center gap-4">
        <UserAvatar user={profileUser} size="lg" />
        <div>
          <h2 className="text-lg font-bold">{profileUser.displayName}</h2>
          <p className="text-xs text-slate-500">
            {ACADEMIC_RANK_LABELS[profileUser.academicRank]} · {profileUser.emailPlaceholder}
          </p>
          <p className="mt-1 text-sm text-slate-600 dark:text-slate-300">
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
            className="w-full text-left p-3 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-sm font-medium"
          >
            {t.title} · <span className="text-xs text-slate-500">{TASK_STATUS_LABELS[t.status]}</span>
          </button>
        ))}
      </div>
    </div>
  );
};

export const ReportsView: React.FC = () => {
  const { visibleTasks, showToast } = useAppState();
  const [csvOpen, setCsvOpen] = useState(false);

  const total = visibleTasks.length;
  const done = visibleTasks.filter((t) => t.status === 'done').length;
  const overdue = visibleTasks.filter(
    (t) => t.dueDate < DEMO_TODAY && t.status !== 'done',
  ).length;
  const csv = [
    'id,title,status,priority,dueDate,progress,restricted',
    ...visibleTasks.map(
      (t) =>
        `"${t.id}","${t.title.replace(/"/g, '""')}","${t.status}","${t.priority}","${t.dueDate}",${t.progress},${t.restricted}`,
    ),
  ].join('\n');

  return (
    <div className="space-y-4">
      <SectionHeader
        title="Reports & CSV Preview"
        subtitle="Computed only from visible demo tasks"
        action={
          <button
            type="button"
            onClick={() => setCsvOpen((v) => !v)}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold border border-slate-300 dark:border-slate-700"
          >
            <Download className="w-3.5 h-3.5" /> {csvOpen ? 'Hide CSV' : 'CSV Preview'}
          </button>
        }
      />
      <div className="grid grid-cols-3 gap-3">
        <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
          <div className="text-2xl font-bold">{total}</div>
          <div className="text-xs text-slate-500">Visible Tasks</div>
        </div>
        <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
          <div className="text-2xl font-bold text-emerald-600">{done}</div>
          <div className="text-xs text-slate-500">Completed</div>
        </div>
        <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
          <div className="text-2xl font-bold text-red-600">{overdue}</div>
          <div className="text-xs text-slate-500">Overdue</div>
        </div>
      </div>

      <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2.5">
        {(Object.keys(TASK_STATUS_LABELS) as TaskStatus[]).map((s) => {
          const count = visibleTasks.filter((t) => t.status === s).length;
          const pct = total === 0 ? 0 : Math.round((count / total) * 100);
          return (
            <div key={s} className="space-y-1">
              <div className="flex justify-between text-xs">
                <span>{TASK_STATUS_LABELS[s]}</span>
                <span>{count}</span>
              </div>
              <div className="h-2 rounded-full bg-slate-200 dark:bg-slate-800 overflow-hidden">
                <div className="h-full bg-blue-600" style={{ width: `${pct}%` }} />
              </div>
            </div>
          );
        })}
      </div>

      {csvOpen && (
        <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-slate-900 text-slate-100 space-y-2">
          <div className="flex justify-between items-center text-xs">
            <span>Demo CSV Preview (File download not connected)</span>
            <button
              type="button"
              onClick={() => {
                navigator.clipboard?.writeText(csv);
                showToast('Copied CSV preview to clipboard');
              }}
              className="px-2.5 py-1 rounded bg-blue-600 text-white"
            >
              Copy CSV
            </button>
          </div>
          <pre className="text-xs overflow-x-auto whitespace-pre-wrap">{csv}</pre>
        </div>
      )}
    </div>
  );
};

export const NotificationsView: React.FC = () => {
  const { notifications, markNotificationRead, markAllNotificationsRead, navigate } = useAppState();
  return (
    <div className="space-y-4">
      <SectionHeader
        title="Notifications (Local Demo Inbox)"
        subtitle="Push notifications are not connected in this frontend demo."
        action={
          <div className="flex gap-2">
            <button
              type="button"
              onClick={markAllNotificationsRead}
              className="px-3 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700"
            >
              Mark all read
            </button>
            <button
              type="button"
              onClick={() => navigate('notification-settings')}
              className="px-3 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700"
            >
              Preferences
            </button>
          </div>
        }
      />
      <div className="space-y-2">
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
            className={`w-full text-left p-4 rounded-xl border ${
              n.read
                ? 'border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900'
                : 'border-blue-300 dark:border-blue-800 bg-blue-50/50 dark:bg-blue-950/20'
            }`}
          >
            <div className="flex items-center justify-between">
              <span className="text-sm font-semibold">{n.title}</span>
              <span className="text-xs text-slate-500">{n.timestamp}</span>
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
    <div className="space-y-4">
      <button
        type="button"
        onClick={() => navigate('notifications')}
        className="text-xs font-medium text-blue-600 hover:underline"
      >
        ← Back to Notifications
      </button>
      <SectionHeader
        title="Notification Settings"
        subtitle="Not connected in this frontend demo — saved locally only."
      />
      <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        {(
          [
            ['assignments', 'Task assignments'],
            ['reviews', 'Review requests'],
            ['deadlines', 'Deadline reminders'],
            ['comments', 'Comments & mentions'],
            ['quietHoursEnabled', `Quiet hours (${notificationPrefs.quietHoursStart} – ${notificationPrefs.quietHoursEnd})`],
            ['hideDetailsOnLockScreen', 'Hide restricted task details on lock screen'],
          ] as const
        ).map(([key, label]) => (
          <label key={key} className="flex items-center justify-between text-sm cursor-pointer">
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
  } = useAppState();
  const [name, setName] = useState(currentUser.displayName);
  const [focus, setFocus] = useState(currentUser.researchFocus);

  return (
    <div className="space-y-5">
      <SectionHeader
        title="Settings & Auth Demo"
        subtitle="Full Flutter Android codebase is located in lib/."
      />
      <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="flex items-center justify-between">
          <span className="text-sm font-medium">Dark Mode</span>
          <button
            type="button"
            onClick={toggleDarkMode}
            className="px-3 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700"
          >
            {darkMode ? 'Dark' : 'Light'}
          </button>
        </div>
        <div className="grid grid-cols-1 md:grid-cols-2 gap-2">
          <input
            type="text"
            value={name}
            onChange={(e) => setName(e.target.value)}
            className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
            placeholder="Display name"
          />
          <input
            type="text"
            value={focus}
            onChange={(e) => setFocus(e.target.value)}
            className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
            placeholder="Research focus"
          />
        </div>
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={() => updateCurrentUserProfile({ displayName: name, researchFocus: focus })}
            className="px-3 py-1.5 text-xs font-semibold rounded-lg bg-blue-600 text-white"
          >
            Save Demo Profile
          </button>
          <button
            type="button"
            onClick={() => navigate('auth-demo')}
            className="px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-300 dark:border-slate-700"
          >
            Open Auth Presentation Flows
          </button>
          <button
            type="button"
            onClick={resetDemoState}
            className="px-3 py-1.5 text-xs font-medium rounded-lg border border-red-300 text-red-600"
          >
            Reset All Demo Data
          </button>
        </div>
        <div className="pt-2 border-t border-slate-200 dark:border-slate-800">
          <label className="block text-xs text-slate-500 mb-1">
            Server URL Placeholder (Backups & sync not connected in frontend demo)
          </label>
          <input
            type="text"
            value={placeholderServerUrl}
            onChange={(e) => setPlaceholderServerUrl(e.target.value)}
            className="w-full px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
          />
        </div>
      </div>
    </div>
  );
};

export const AdminView: React.FC = () => {
  const {
    currentUser,
    approvals,
    resolveApproval,
    categories,
    addCategory,
    groupDetails,
    releases,
    toggleSimulatedAdminRole,
  } = useAppState();
  const [catName, setCatName] = useState('');

  const isOwner = hasAdminRole(currentUser, AdminRole.Owner);
  const isDev = hasAdminRole(currentUser, AdminRole.Developer);
  const isCatAdmin = hasAdminRole(currentUser, AdminRole.CategoryAdmin) || isOwner;

  return (
    <div className="space-y-5">
      <SectionHeader
        title="Admin Simulation"
        subtitle="Simulated client-side role preview only. Admin roles do not expose personal lists or restricted tasks."
      />

      <div className="flex flex-wrap gap-2">
        {([AdminRole.Owner, AdminRole.Developer, AdminRole.CategoryAdmin] as const).map((role) => {
          const active = hasAdminRole(currentUser, role);
          return (
            <button
              key={role}
              type="button"
              onClick={() => toggleSimulatedAdminRole(role)}
              className={`px-3 py-1.5 rounded-lg text-xs font-medium border ${
                active
                  ? 'bg-indigo-600 text-white border-indigo-600'
                  : 'border-slate-300 dark:border-slate-700'
              }`}
            >
              Toggle {ADMIN_ROLE_LABELS[role]}
            </button>
          );
        })}
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
        <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
          <h3 className="text-sm font-semibold flex items-center gap-2">
            <Shield className="w-4 h-4 text-indigo-600" /> Member Approvals (Owner)
          </h3>
          {!isOwner ? (
            <p className="text-xs text-slate-500">Enable Owner role above to manage approvals.</p>
          ) : (
            approvals.map((a) => (
              <div key={a.id} className="p-3 rounded-lg bg-slate-50 dark:bg-slate-800/50 space-y-1.5">
                <div className="flex justify-between text-xs font-semibold">
                  <span>{a.displayName}</span>
                  <span>{a.status}</span>
                </div>
                <p className="text-xs text-slate-500">{a.note}</p>
                {a.status === 'pending' && (
                  <div className="flex gap-2">
                    <button
                      type="button"
                      onClick={() => resolveApproval(a.id, 'approved')}
                      className="px-2.5 py-1 text-xs rounded bg-blue-600 text-white"
                    >
                      Approve
                    </button>
                    <button
                      type="button"
                      onClick={() => resolveApproval(a.id, 'declined')}
                      className="px-2.5 py-1 text-xs rounded border border-slate-300 dark:border-slate-700"
                    >
                      Decline
                    </button>
                  </div>
                )}
              </div>
            ))
          )}
        </div>

        <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
          <h3 className="text-sm font-semibold">Categories (Category Admin / Owner)</h3>
          {!isCatAdmin ? (
            <p className="text-xs text-slate-500">Enable Category admin or Owner role to edit categories.</p>
          ) : (
            <>
              <div className="flex gap-2">
                <input
                  type="text"
                  value={catName}
                  onChange={(e) => setCatName(e.target.value)}
                  placeholder="New category..."
                  className="flex-1 px-3 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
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
                  className="px-3 py-1.5 text-xs rounded-lg bg-blue-600 text-white"
                >
                  Add
                </button>
              </div>
              <div className="flex flex-wrap gap-1.5">
                {categories.map((c) => (
                  <span
                    key={c.id}
                    className="px-2.5 py-1 rounded-md text-xs bg-slate-100 dark:bg-slate-800"
                  >
                    {c.name}
                  </span>
                ))}
              </div>
            </>
          )}
          <div className="pt-2 border-t border-slate-200 dark:border-slate-800 text-xs text-slate-500">
            <strong>{groupDetails.groupName}</strong> · Backups not connected in this frontend demo.
          </div>
          {isDev && (
            <div className="pt-2 border-t border-slate-200 dark:border-slate-800 text-xs">
              Latest release preview: v{releases[0]?.version} ({releases[0]?.channel})
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export const AuthDemoView: React.FC = () => {
  const { navigate } = useAppState();
  const [tab, setTab] = useState<
    'sign-in' | 'sign-up' | 'confirm-email' | 'reset-password' | 'pending-approval'
  >('sign-in');

  return (
    <div className="max-w-md mx-auto space-y-4">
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
            className={`px-2.5 py-1 rounded-lg text-xs border ${
              tab === id ? 'bg-blue-600 text-white border-blue-600' : 'border-slate-300 dark:border-slate-700'
            }`}
          >
            {label}
          </button>
        ))}
      </div>
      <div className="p-5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="text-sm font-semibold capitalize">{tab.replace('-', ' ')} (Demo)</div>
        <p className="text-xs text-slate-500">
          Interactive demo flow placeholder. Use the button below to return directly to the WTMG workspace.
        </p>
        <button
          type="button"
          onClick={() => navigate('home')}
          className="w-full py-2 rounded-lg text-xs font-semibold bg-blue-600 text-white"
        >
          Continue to Demo Workspace
        </button>
      </div>
    </div>
  );
};

export const NavIcons = { Bell, Calendar, Lock, Settings, Users };
