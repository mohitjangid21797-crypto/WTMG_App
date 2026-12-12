import React, { useState } from 'react';
import {
  Activity,
  ArrowLeft,
  BarChart3,
  Bell,
  Calendar,
  ChevronLeft,
  ChevronRight,
  Download,
  FileText,
  GanttChart,
  Lock,
  LogIn,
  Plus,
  Search,
  Settings,
  Shield,
  Trash2,
  Upload,
  Users,
  X,
} from 'lucide-react';
import { formatTimestamp, getTodayIso } from '../data/demo/demoData';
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

export const MoreHubView: React.FC<{ onSelect?: () => void }> = ({ onSelect }) => {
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
      subtitle: 'Productivity metrics, CSV & PDF export',
      icon: <BarChart3 className="w-4 h-4 text-blue-600" />,
      route: 'reports' as const,
    },
  ];

  const group = [
    {
      title: 'Research Team',
      subtitle: 'Members, academic ranks & supervisors',
      icon: <Users className="w-4 h-4 text-blue-600" />,
      route: 'team' as const,
    },
    {
      title: unreadNotificationCount > 0 ? `Notifications (${unreadNotificationCount} unread)` : 'Notifications',
      subtitle: 'Workspace activity inbox & preferences',
      icon: <Bell className="w-4 h-4 text-blue-600" />,
      route: 'notifications' as const,
    },
    {
      title: 'Settings',
      subtitle: 'Profile, appearance, backup & export',
      icon: <Settings className="w-4 h-4 text-blue-600" />,
      route: 'settings' as const,
    },
    {
      title: 'Group Admin',
      subtitle: 'Approvals, roles, categories & backups',
      icon: <Shield className="w-4 h-4 text-blue-600" />,
      route: 'admin' as const,
    },
    {
      title: 'Account & Access',
      subtitle: 'Sign in, membership requests & verification',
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
            onClick={() => {
              onSelect?.();
              navigate(item.route);
            }}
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
  const todayIso = getTodayIso();
  const [selectedDate, setSelectedDate] = useState(todayIso);
  const [viewMonth, setViewMonth] = useState(() => {
    const now = new Date();
    return { year: now.getFullYear(), month: now.getMonth() };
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
        {visibleProjects.length === 0 ? (
          <EmptyState
            title="No project timelines"
            description="Create a project to view its schedule and progress window here."
            action={
              <button
                type="button"
                onClick={() => navigate('projects')}
                className="px-3 py-1.5 text-xs font-semibold rounded-xl bg-blue-600 text-white"
              >
                Go to Projects
              </button>
            }
          />
        ) : (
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
        )}
      </div>
    );
  }

  const daysInMonth = new Date(viewMonth.year, viewMonth.month + 1, 0).getDate();
  const monthPrefix = `${viewMonth.year}-${String(viewMonth.month + 1).padStart(2, '0')}`;
  const monthLabel = new Date(viewMonth.year, viewMonth.month, 1).toLocaleString('en-US', {
    month: 'long',
    year: 'numeric',
  });
  const days = Array.from({ length: daysInMonth }, (_, i) => {
    const d = String(i + 1).padStart(2, '0');
    return `${monthPrefix}-${d}`;
  });

  const shiftMonth = (delta: number) => {
    const d = new Date(viewMonth.year, viewMonth.month + delta, 1);
    setViewMonth({ year: d.getFullYear(), month: d.getMonth() });
  };

  const dayTasks = visibleTasks.filter((t) => t.dueDate === selectedDate);

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title={monthLabel}
        subtitle="Tap a day to inspect deadlines"
        action={
          <div className="flex items-center gap-1.5">
            <button
              type="button"
              aria-label="Previous month"
              onClick={() => shiftMonth(-1)}
              className="p-1.5 rounded-xl border border-slate-300 dark:border-slate-700"
            >
              <ChevronLeft className="w-3.5 h-3.5" />
            </button>
            <button
              type="button"
              aria-label="Next month"
              onClick={() => shiftMonth(1)}
              className="p-1.5 rounded-xl border border-slate-300 dark:border-slate-700"
            >
              <ChevronRight className="w-3.5 h-3.5" />
            </button>
            <button
              type="button"
              onClick={() => navigate('timeline')}
              className="px-3 py-1.5 text-xs font-semibold rounded-xl border border-slate-300 dark:border-slate-700"
            >
              Timeline
            </button>
          </div>
        }
      />
      <div className="grid grid-cols-7 gap-1 p-3 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900">
        {days.map((iso) => {
          const count = visibleTasks.filter((t) => t.dueDate === iso).length;
          const active = iso === selectedDate;
          const isToday = iso === todayIso;
          return (
            <button
              key={iso}
              type="button"
              onClick={() => setSelectedDate(iso)}
              className={`py-2 rounded-xl text-center border text-xs ${
                active
                  ? 'bg-blue-600 text-white border-blue-600'
                  : isToday
                    ? 'border-blue-400 text-blue-600'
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
        <EmptyState title="No tasks due" description="Select another highlighted date or add a task." />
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
  const { users, usersById, visibleTasks, addMember, removeMember, navigate, showToast } =
    useAppState();
  const [addOpen, setAddOpen] = useState(false);
  const [displayName, setDisplayName] = useState('');
  const [email, setEmail] = useState('');
  const [rank, setRank] = useState<AcademicRank>(AcademicRank.PhD);
  const [researchFocus, setResearchFocus] = useState('');
  const [supervisorId, setSupervisorId] = useState('');
  const [adminRoles, setAdminRoles] = useState<AdminRole[]>([]);

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Team & Academic Hierarchy"
        subtitle="Members, academic ranks, admin roles, and supervision links"
        action={
          <button
            type="button"
            onClick={() => setAddOpen(true)}
            className="inline-flex items-center gap-1 px-3 py-1.5 rounded-xl text-xs font-semibold bg-blue-600 text-white"
          >
            <Plus className="w-3.5 h-3.5" /> Add Member
          </button>
        }
      />

      <div className="space-y-2.5">
        {users.map((u) => {
          const count = visibleTasks.filter((t) => t.assigneeIds.includes(u.id)).length;
          return (
            <div
              key={u.id}
              className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-start gap-3"
            >
              <button
                type="button"
                onClick={() => navigate('profile', { userId: u.id })}
                className="flex-1 min-w-0 text-left flex items-start gap-3"
              >
                <UserAvatar user={u} size="md" />
                <div className="min-w-0 flex-1 space-y-1">
                  <div className="flex items-center justify-between gap-2">
                    <span className="font-bold text-sm truncate">{u.displayName}</span>
                    <span className="text-xs font-semibold text-blue-600 shrink-0">
                      {count} tasks
                    </span>
                  </div>
                  <div className="text-xs text-slate-600 dark:text-slate-400">
                    {ACADEMIC_RANK_LABELS[u.academicRank]}
                    {u.adminRoles.length > 0 &&
                      ` · Admin: ${u.adminRoles.map((r) => ADMIN_ROLE_LABELS[r]).join(', ')}`}
                  </div>
                  {u.researchFocus && <p className="text-xs text-slate-500">{u.researchFocus}</p>}
                  {u.supervisorIds.length > 0 && (
                    <p className="text-[11px] text-slate-500">
                      Supervisor:{' '}
                      {u.supervisorIds.map((id) => usersById[id]?.displayName ?? id).join(', ')}
                    </p>
                  )}
                </div>
              </button>
              {users.length > 1 && (
                <button
                  type="button"
                  aria-label="Remove member"
                  onClick={() => removeMember(u.id)}
                  className="p-1.5 text-slate-400 hover:text-red-600"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              )}
            </div>
          );
        })}
      </div>

      {addOpen && (
        <div className="fixed inset-0 z-50 bg-slate-950/50 flex items-end sm:items-center justify-center">
          <div className="w-full max-w-md max-h-[90vh] overflow-y-auto rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-5 space-y-3">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-bold">Add Team Member</h3>
              <button type="button" onClick={() => setAddOpen(false)}>
                <X className="w-4 h-4" />
              </button>
            </div>
            <input
              type="text"
              value={displayName}
              onChange={(e) => setDisplayName(e.target.value)}
              placeholder="Full name *"
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="Academic email *"
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <select
              value={rank}
              onChange={(e) => setRank(e.target.value as AcademicRank)}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
            >
              {(Object.keys(ACADEMIC_RANK_LABELS) as AcademicRank[]).map((r) => (
                <option key={r} value={r}>
                  {ACADEMIC_RANK_LABELS[r]}
                </option>
              ))}
            </select>
            <input
              type="text"
              value={researchFocus}
              onChange={(e) => setResearchFocus(e.target.value)}
              placeholder="Research focus"
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <select
              value={supervisorId}
              onChange={(e) => setSupervisorId(e.target.value)}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
            >
              <option value="">No supervisor assigned</option>
              {users.map((u) => (
                <option key={u.id} value={u.id}>
                  Supervisor: {u.displayName}
                </option>
              ))}
            </select>
            <div className="space-y-1">
              <div className="text-xs font-semibold">Admin Roles</div>
              <div className="flex flex-wrap gap-1.5">
                {([AdminRole.Owner, AdminRole.Developer, AdminRole.CategoryAdmin] as const).map(
                  (role) => {
                    const active = adminRoles.includes(role);
                    return (
                      <button
                        key={role}
                        type="button"
                        onClick={() =>
                          setAdminRoles((prev) =>
                            active ? prev.filter((r) => r !== role) : [...prev, role],
                          )
                        }
                        className={`px-2.5 py-1 rounded-lg text-xs border ${
                          active
                            ? 'bg-indigo-600 text-white border-indigo-600'
                            : 'border-slate-300 dark:border-slate-700'
                        }`}
                      >
                        {ADMIN_ROLE_LABELS[role]}
                      </button>
                    );
                  },
                )}
              </div>
            </div>
            <button
              type="button"
              onClick={() => {
                if (!displayName.trim() || !email.trim()) {
                  showToast('Name and email are required.');
                  return;
                }
                addMember({
                  displayName,
                  email,
                  academicRank: rank,
                  adminRoles,
                  researchFocus,
                  supervisorIds: supervisorId ? [supervisorId] : [],
                  coSupervisorIds: [],
                  mentorIds: [],
                });
                setDisplayName('');
                setEmail('');
                setResearchFocus('');
                setSupervisorId('');
                setAdminRoles([]);
                setAddOpen(false);
              }}
              className="w-full py-2.5 rounded-xl text-xs font-semibold bg-blue-600 text-white"
            >
              Add Member
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

export const ProfileView: React.FC = () => {
  const { routeParams, usersById, currentUser, visibleLists, visibleTasks, navigate } =
    useAppState();
  if (!currentUser) return null;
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
          {profileUser.researchFocus && (
            <p className="mt-1 text-xs text-slate-600 dark:text-slate-300">
              {profileUser.researchFocus}
            </p>
          )}
        </div>
      </div>
      <SectionHeader
        title={`Visible Lists (${lists.length}) & Tasks (${tasks.length})`}
        subtitle="Private personal lists and restricted tasks stay hidden."
      />
      {tasks.length === 0 ? (
        <p className="text-xs text-slate-500">No visible tasks for this member yet.</p>
      ) : (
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
      )}
    </div>
  );
};

export const ReportsView: React.FC = () => {
  const { visibleTasks, visibleProjects, categories, currentUser, groupDetails, showToast } =
    useAppState();
  const [exportPreview, setExportPreview] = useState<'none' | 'csv' | 'pdf'>('none');

  if (!currentUser) return null;

  const today = getTodayIso();
  const total = visibleTasks.length;
  const done = visibleTasks.filter((t) => t.status === 'done').length;
  const overdue = visibleTasks.filter(
    (t) => t.dueDate < today && t.status !== 'done',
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

  const csvFileName = `WTMG_Tasks_${today}.csv`;

  const csv = [
    'id,title,status,priority,dueDate,progress,restricted',
    ...visibleTasks.map(
      (t) =>
        `"${t.id}","${t.title.replace(/"/g, '""')}","${t.status}","${t.priority}","${t.dueDate}",${t.progress},${t.restricted}`,
    ),
  ].join('\n');

  const formattedPdfSummary = [
    'WTMG — RESEARCH PRODUCTIVITY REPORT',
    `Group: ${groupDetails.groupName || 'Research Workspace'}`,
    `Prepared for: ${currentUser.displayName} (${ACADEMIC_RANK_LABELS[currentUser.academicRank]})`,
    `Date: ${today}`,
    '',
    `Completion Rate: ${completionRate}% (${done}/${total} tasks)`,
    `Average Task Progress: ${avgTaskProgress}%`,
    `Subtasks Completed: ${doneSubtasks}/${totalSubtasks}`,
    `Overdue Tasks: ${overdue} · Pending Reviews: ${pendingReviews}`,
    `Visible Projects Avg Progress: ${avgProjectProgress}% (${visibleProjects.length} projects)`,
  ].join('\n');

  const downloadCsv = () => {
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = csvFileName;
    a.click();
    URL.revokeObjectURL(url);
    showToast(`Downloaded ${csvFileName}`);
  };

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Reports & Export"
        subtitle="Computed directly from your workspace tasks and projects"
      />
      <div className="flex flex-wrap gap-2">
        <button
          type="button"
          onClick={() => setExportPreview((v) => (v === 'csv' ? 'none' : 'csv'))}
          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        >
          <Download className="w-3.5 h-3.5" />{' '}
          {exportPreview === 'csv' ? 'Hide CSV' : 'CSV Export'}
        </button>
        <button
          type="button"
          onClick={() => setExportPreview((v) => (v === 'pdf' ? 'none' : 'pdf'))}
          className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-semibold bg-blue-600 text-white hover:bg-blue-700"
        >
          <FileText className="w-3.5 h-3.5" />{' '}
          {exportPreview === 'pdf' ? 'Hide Report' : 'Printable Report'}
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
              <div className="text-[11px] font-semibold text-slate-700">
                {groupDetails.groupName || 'WTMG Workspace'}
              </div>
              <div className="text-[11px] text-slate-500 mt-0.5">
                {currentUser.displayName} ({ACADEMIC_RANK_LABELS[currentUser.academicRank]}) ·{' '}
                {today}
              </div>
            </div>
            <span className="px-2 py-0.5 rounded text-[10px] font-bold bg-blue-50 text-blue-700 border border-blue-200 shrink-0">
              REPORT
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
            {categories.length > 0 && (
              <>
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
              </>
            )}
          </div>

          <div className="pt-2 border-t border-slate-200 flex gap-2 text-[11px]">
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
              onClick={() => window.print()}
              className="flex-1 py-2 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Print / Save PDF
            </button>
          </div>
        </div>
      )}

      {exportPreview === 'csv' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-slate-900 text-slate-100 space-y-2">
          <div className="flex justify-between items-center text-xs">
            <span>{csvFileName}</span>
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => {
                  navigator.clipboard?.writeText(csv);
                  showToast('Copied CSV to clipboard');
                }}
                className="px-2.5 py-1 rounded-lg border border-slate-600 text-white"
              >
                Copy
              </button>
              <button
                type="button"
                onClick={downloadCsv}
                className="px-2.5 py-1 rounded-lg bg-blue-600 text-white"
              >
                Download CSV
              </button>
            </div>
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
        subtitle="Workspace activity & review alerts"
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
      {notifications.length === 0 ? (
        <EmptyState
          title="No notifications"
          description="Alerts for new tasks, comments, reviews, and member requests appear here."
        />
      ) : (
        <div className="space-y-2.5">
          {notifications.map((n) => (
            <button
              key={n.id}
              type="button"
              onClick={() => {
                markNotificationRead(n.id);
                if (n.targetType === 'task' && n.targetId) {
                  navigate('task-detail', { taskId: n.targetId });
                } else if (n.targetType === 'admin') {
                  navigate('admin');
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
      )}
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
        subtitle="Preferences are saved locally for your workspace"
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
    exportWorkspaceJson,
    importWorkspaceJson,
    resetDemoState,
    navigate,
    showToast,
  } = useAppState();
  const [name, setName] = useState(currentUser?.displayName ?? '');
  const [focus, setFocus] = useState(currentUser?.researchFocus ?? '');

  if (!currentUser) return null;

  const handleDownloadBackup = () => {
    const json = exportWorkspaceJson();
    const blob = new Blob([json], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `wtmg_backup_${getTodayIso()}.json`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('Exported workspace JSON backup');
  };

  const handleRestoreFile = (e: React.ChangeEvent<HTMLInputElement>) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      if (typeof reader.result === 'string') {
        importWorkspaceJson(reader.result);
      }
    };
    reader.readAsText(file);
    e.target.value = '';
  };

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Settings"
        subtitle="Manage profile, theme, and local workspace backups"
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
        <div className="text-sm font-semibold">My Profile</div>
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
          Save Profile
        </button>
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2.5 text-xs">
        <div className="text-sm font-semibold">JSON Backup & Sync Endpoint</div>
        <div className="flex flex-wrap gap-2">
          <button
            type="button"
            onClick={handleDownloadBackup}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-blue-600 text-white font-semibold"
          >
            <Download className="w-3.5 h-3.5" /> Export JSON Backup
          </button>
          <label className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 font-semibold cursor-pointer">
            <Upload className="w-3.5 h-3.5" /> Restore JSON
            <input type="file" accept=".json,application/json" onChange={handleRestoreFile} className="hidden" />
          </label>
        </div>
        <input
          type="text"
          value={placeholderServerUrl}
          onChange={(e) => setPlaceholderServerUrl(e.target.value)}
          placeholder="Optional remote server endpoint URL"
          className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
        />
        <button
          type="button"
          onClick={() => showToast('Server endpoint URL saved locally')}
          className="px-3 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 font-semibold"
        >
          Save Endpoint URL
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
          <span>Group Admin</span>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>
        <button
          type="button"
          onClick={() => navigate('auth-demo')}
          className="w-full text-left px-4 py-3 text-xs font-semibold flex items-center justify-between"
        >
          <span>Account & Membership Requests</span>
          <ChevronRight className="w-4 h-4 text-slate-400" />
        </button>
        <button
          type="button"
          onClick={resetDemoState}
          className="w-full text-left px-4 py-3 text-xs font-bold text-red-600"
        >
          Clear All Workspace Data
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
    deleteCategory,
    groupDetails,
    updateGroupDetails,
    releases,
    addRelease,
    visibleTasks,
    toggleSimulatedAdminRole,
    exportWorkspaceJson,
    importWorkspaceJson,
    showToast,
  } = useAppState();
  const [section, setSection] = useState<
    'approvals' | 'people' | 'categories' | 'group' | 'backups' | 'releases' | 'status'
  >('approvals');
  const [catName, setCatName] = useState('');
  const [groupNameInput, setGroupNameInput] = useState(groupDetails.groupName);
  const [relVersion, setRelVersion] = useState('');
  const [relNote, setRelNote] = useState('');

  if (!currentUser) return null;

  const isOwner = hasAdminRole(currentUser, AdminRole.Owner);
  const isDev = hasAdminRole(currentUser, AdminRole.Developer);
  const isCatAdmin = hasAdminRole(currentUser, AdminRole.CategoryAdmin) || isOwner;

  const handleExport = () => {
    const json = exportWorkspaceJson();
    const blob = new Blob([json], { type: 'application/json' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url;
    a.download = `wtmg_group_backup_${getTodayIso()}.json`;
    a.click();
    URL.revokeObjectURL(url);
    showToast('Group JSON backup downloaded');
  };

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Group Admin"
        subtitle="Manage onboarding approvals, member roles, categories, and workspace backups."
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
              Owner role is required to manage membership approvals.
            </p>
          ) : approvals.length === 0 ? (
            <p className="text-xs text-slate-500">
              No membership requests yet. New requests submitted from Account & Access appear here.
            </p>
          ) : (
            approvals.map((a) => (
              <div key={a.id} className="p-3 rounded-xl bg-slate-50 dark:bg-slate-800/50 space-y-1.5">
                <div className="flex justify-between text-xs font-bold">
                  <span>{a.displayName}</span>
                  <span>{a.status}</span>
                </div>
                <p className="text-xs text-slate-500">
                  {ACADEMIC_RANK_LABELS[a.requestedRank]} · {a.emailPlaceholder}
                  {a.note ? ` · ${a.note}` : ''}
                </p>
                {a.status === 'pending' && (
                  <div className="flex gap-2">
                    <button
                      type="button"
                      onClick={() => resolveApproval(a.id, 'approved')}
                      className="px-3 py-1 text-xs font-semibold rounded-lg bg-blue-600 text-white"
                    >
                      Approve & Add Member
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
              Owner role is required to edit member ranks and admin roles.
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
              Category Admin or Owner role is required to edit shared categories.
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
                      iconLabel: catName.trim(),
                      displayColor: '#0F766E',
                      description: 'Workspace category',
                    });
                    setCatName('');
                  }}
                  className="px-3 py-1.5 text-xs font-semibold rounded-xl bg-blue-600 text-white"
                >
                  Add
                </button>
              </div>
              {categories.length === 0 ? (
                <p className="text-xs text-slate-500">No categories created yet.</p>
              ) : (
                <div className="flex flex-wrap gap-1.5">
                  {categories.map((c) => (
                    <span
                      key={c.id}
                      className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg text-xs bg-slate-100 dark:bg-slate-800"
                    >
                      <span>{c.name}</span>
                      <button
                        type="button"
                        onClick={() => deleteCategory(c.id)}
                        className="text-slate-400 hover:text-red-600"
                      >
                        <X className="w-3 h-3" />
                      </button>
                    </span>
                  ))}
                </div>
              )}
            </>
          )}
        </div>
      )}

      {section === 'group' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3 text-xs">
          {!isOwner ? (
            <p className="text-slate-500">Owner role is required to edit group details.</p>
          ) : (
            <>
              <input
                type="text"
                value={groupNameInput}
                onChange={(e) => setGroupNameInput(e.target.value)}
                placeholder="Research group name"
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
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3 text-xs">
          <div className="font-bold">Workspace JSON Backup & Restore</div>
          <p className="text-slate-500">
            Export your entire workspace state to a portable JSON file or restore from a previous snapshot.
          </p>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={handleExport}
              className="px-3 py-1.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Download JSON Backup
            </button>
            <label className="px-3 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 font-semibold cursor-pointer">
              Restore JSON File
              <input
                type="file"
                accept=".json,application/json"
                onChange={(e) => {
                  const file = e.target.files?.[0];
                  if (!file) return;
                  const reader = new FileReader();
                  reader.onload = () => {
                    if (typeof reader.result === 'string') importWorkspaceJson(reader.result);
                  };
                  reader.readAsText(file);
                }}
                className="hidden"
              />
            </label>
          </div>
        </div>
      )}

      {section === 'releases' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3 text-xs">
          {!isDev ? (
            <p className="text-slate-500">Developer role is required to log release notes.</p>
          ) : (
            <>
              <div className="flex gap-2">
                <input
                  type="text"
                  value={relVersion}
                  onChange={(e) => setRelVersion(e.target.value)}
                  placeholder="Version (e.g. 1.0.0)"
                  className="w-32 px-2.5 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
                />
                <input
                  type="text"
                  value={relNote}
                  onChange={(e) => setRelNote(e.target.value)}
                  placeholder="Release note..."
                  className="flex-1 px-2.5 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
                />
                <button
                  type="button"
                  onClick={() => {
                    if (!relVersion.trim() || !relNote.trim()) return;
                    addRelease({
                      version: relVersion.trim(),
                      releasedAt: getTodayIso(),
                      channel: 'stable',
                      notes: [relNote.trim()],
                    });
                    setRelVersion('');
                    setRelNote('');
                  }}
                  className="px-3 py-1.5 rounded-xl bg-blue-600 text-white font-semibold"
                >
                  Add
                </button>
              </div>
              {releases.length === 0 ? (
                <p className="text-slate-500">No release notes logged yet.</p>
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
            </>
          )}
        </div>
      )}

      {section === 'status' && (
        <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2 text-xs">
          <div className="font-bold flex items-center gap-1.5">
            <Activity className="w-4 h-4 text-emerald-600" /> Workspace Diagnostics
          </div>
          <div>Visible tasks: {visibleTasks.length}</div>
          <div>Registered members: {users.length}</div>
          <div>Storage: Browser localStorage (saved at {formatTimestamp()})</div>
        </div>
      )}
    </div>
  );
};

export const AuthDemoView: React.FC = () => {
  const { users, signInByEmail, submitApprovalRequest, navigate, showToast } = useAppState();
  const [tab, setTab] = useState<
    'sign-in' | 'sign-up' | 'confirm-email' | 'reset-password' | 'pending-approval'
  >('sign-in');
  const [signInEmail, setSignInEmail] = useState('');
  const [reqName, setReqName] = useState('');
  const [reqEmail, setReqEmail] = useState('');
  const [reqRank, setReqRank] = useState<AcademicRank>(AcademicRank.PhD);
  const [reqSupervisor, setReqSupervisor] = useState('');
  const [reqNote, setReqNote] = useState('');

  return (
    <div className="space-y-4 pb-8">
      <SectionHeader
        title="Account & Access"
        subtitle="Sign in with a member email or submit a membership approval request."
      />
      <div className="flex flex-wrap gap-1.5">
        {(
          [
            ['sign-in', 'Sign in'],
            ['sign-up', 'Request Access'],
            ['confirm-email', 'Verify Email'],
            ['reset-password', 'Reset Password'],
            ['pending-approval', 'Pending'],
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
            <div className="text-sm font-bold">Sign In to Workspace</div>
            <input
              type="email"
              value={signInEmail}
              onChange={(e) => setSignInEmail(e.target.value)}
              placeholder="Enter registered member email..."
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <button
              type="button"
              onClick={() => {
                if (signInByEmail(signInEmail)) {
                  navigate('home');
                }
              }}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Sign In
            </button>
          </>
        )}

        {tab === 'sign-up' && (
          <>
            <div className="text-sm font-bold">Request Membership</div>
            <input
              type="text"
              value={reqName}
              onChange={(e) => setReqName(e.target.value)}
              placeholder="Full name *"
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <input
              type="email"
              value={reqEmail}
              onChange={(e) => setReqEmail(e.target.value)}
              placeholder="Academic email *"
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <select
              value={reqRank}
              onChange={(e) => setReqRank(e.target.value as AcademicRank)}
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
            >
              {(Object.keys(ACADEMIC_RANK_LABELS) as AcademicRank[]).map((r) => (
                <option key={r} value={r}>
                  {ACADEMIC_RANK_LABELS[r]}
                </option>
              ))}
            </select>
            {users.length > 0 && (
              <select
                value={reqSupervisor}
                onChange={(e) => setReqSupervisor(e.target.value)}
                className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
              >
                <option value="">Preferred supervisor (optional)</option>
                {users.map((u) => (
                  <option key={u.id} value={u.id}>
                    {u.displayName}
                  </option>
                ))}
              </select>
            )}
            <textarea
              rows={2}
              value={reqNote}
              onChange={(e) => setReqNote(e.target.value)}
              placeholder="Research topic or brief note"
              className="w-full px-3 py-2 rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <button
              type="button"
              onClick={() => {
                if (!reqName.trim() || !reqEmail.trim()) {
                  showToast('Name and email are required.');
                  return;
                }
                submitApprovalRequest({
                  displayName: reqName,
                  email: reqEmail,
                  requestedRank: reqRank,
                  requestedSupervisorId: reqSupervisor || undefined,
                  note: reqNote,
                });
                setReqName('');
                setReqEmail('');
                setReqNote('');
                setTab('pending-approval');
              }}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Submit Request
            </button>
          </>
        )}

        {tab === 'confirm-email' && (
          <>
            <div className="text-sm font-bold">Verify Academic Email</div>
            <p className="text-slate-500">
              Confirm your institutional email address to proceed to group approval.
            </p>
            <button
              type="button"
              onClick={() => setTab('pending-approval')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Continue to Pending Approval
            </button>
          </>
        )}

        {tab === 'reset-password' && (
          <>
            <div className="text-sm font-bold">Reset Access</div>
            <p className="text-slate-500">
              Local profiles are stored on this device. Contact your Workspace Owner in Group Admin
              to update member access.
            </p>
            <button
              type="button"
              onClick={() => navigate('team')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              View Research Team
            </button>
          </>
        )}

        {tab === 'pending-approval' && (
          <>
            <div className="text-sm font-bold">Pending Group Approval</div>
            <p className="text-slate-500">
              Your membership request has been added to Group Admin → Approvals for review.
            </p>
            <button
              type="button"
              onClick={() => navigate('admin')}
              className="w-full py-2.5 rounded-xl bg-blue-600 text-white font-semibold"
            >
              Open Approvals Queue
            </button>
          </>
        )}
      </div>
    </div>
  );
};

export const NavIcons = { Bell, Calendar, Lock, Settings, Users };
