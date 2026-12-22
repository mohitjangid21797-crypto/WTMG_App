import { useEffect, useMemo, useState } from 'react';
import {
  Boxes,
  CalendarDays,
  CheckCircle2,
  Eye,
  FolderKanban,
  LayoutDashboard,
  ListTodo,
  LogOut,
  Plus,
  Settings,
  Users,
  X,
} from 'lucide-react';
import { CalendarGrid } from './components/CalendarGrid';
import { SignInView } from './components/SignInView';
import { CreateTaskModal, TaskDetailModal } from './components/TaskModals';
import {
  ACADEMIC_RANKS,
  TASK_PRIORITY_LABELS,
  TASK_STATUS_LABELS,
  type AcademicRankKey,
  type DeadlineFilter,
  type DemoUser,
  type NavTab,
  type ProjectItem,
  type TaskItem,
  type TaskPriority,
  type TaskStatus,
  type ThemePreference,
} from './types';
import {
  buildInitials,
  colorForMemberKey,
  formatReadableDate,
  fromDateKey,
  statusBadgeClass,
  toDateKey,
} from './utils/calendar';

export function App() {
  const [themePref, setThemePref] = useState<ThemePreference>('light');
  const [isDark, setIsDark] = useState(false);

  // In-memory local demo session state (cleared on Exit Demo)
  const [demoUser, setDemoUser] = useState<DemoUser | null>(null);
  const [activeTab, setActiveTab] = useState<NavTab>('dashboard');
  const [tasks, setTasks] = useState<TaskItem[]>([]);
  const [projects, setProjects] = useState<ProjectItem[]>([]);
  const [selectedDate, setSelectedDate] = useState<string | null>(null);
  const [statusFilter, setStatusFilter] = useState<TaskStatus | 'all'>('all');
  const [priorityFilter, setPriorityFilter] = useState<TaskPriority | 'all'>('all');
  const [deadlineFilter, setDeadlineFilter] = useState<DeadlineFilter>('all');

  const [showCreateTask, setShowCreateTask] = useState(false);
  const [activeTask, setActiveTask] = useState<TaskItem | null>(null);
  const [newProjectName, setNewProjectName] = useState('');
  const [newProjectDesc, setNewProjectDesc] = useState('');

  useEffect(() => {
    const media = window.matchMedia('(prefers-color-scheme: dark)');
    const update = () => {
      const dark = themePref === 'dark' || (themePref === 'system' && media.matches);
      setIsDark(dark);
      document.documentElement.classList.toggle('dark', dark);
    };
    update();
    media.addEventListener('change', update);
    return () => media.removeEventListener('change', update);
  }, [themePref]);

  const handleEnterDemo = (details: {
    displayName: string;
    email: string;
    rank: AcademicRankKey;
  }) => {
    const effectiveEmail = details.email || 'demo.researcher@local.demo';
    const derivedFromEmail = details.email.includes('@')
      ? details.email
          .split('@')[0]
          .split(/[._\-+]+/)
          .filter(Boolean)
          .map((p) => p[0].toUpperCase() + p.slice(1))
          .join(' ')
      : '';
    const effectiveName = details.displayName || derivedFromEmail || 'Demo Researcher';

    setDemoUser({
      id: 'usr-demo-local',
      displayName: effectiveName,
      email: effectiveEmail,
      rank: details.rank,
      initials: buildInitials(effectiveName),
      emailVerified: false,
      isOwner: false,
      isDeveloper: false,
      isCategoryAdmin: false,
      accountStatusLabel: 'Local Demo (Unauthenticated)',
      verificationLabel: 'Details Unverified',
    });
    setTasks([]);
    setProjects([]);
    setSelectedDate(null);
    setStatusFilter('all');
    setPriorityFilter('all');
    setDeadlineFilter('all');
    setActiveTab('dashboard');
  };

  const handleExitDemo = () => {
    setDemoUser(null);
    setTasks([]);
    setProjects([]);
    setSelectedDate(null);
    setActiveTask(null);
    setShowCreateTask(false);
    setActiveTab('dashboard');
  };

  const todayKey = useMemo(() => toDateKey(new Date()), []);

  const filteredTasks = useMemo(() => {
    return [...tasks]
      .filter((t) => {
        if (statusFilter !== 'all' && t.status !== statusFilter) return false;
        if (priorityFilter !== 'all' && t.priority !== priorityFilter) return false;
        if (selectedDate !== null && t.dueDate !== selectedDate) return false;
        if (deadlineFilter === 'overdue' && !(t.dueDate < todayKey && t.status !== 'done')) {
          return false;
        }
        if (deadlineFilter === 'today' && t.dueDate !== todayKey) return false;
        if (deadlineFilter === 'upcoming' && t.dueDate <= todayKey) return false;
        return true;
      })
      .sort((a, b) => a.dueDate.localeCompare(b.dueDate));
  }, [deadlineFilter, priorityFilter, selectedDate, statusFilter, tasks, todayKey]);

  if (!demoUser) {
    return <SignInView onEnterDemo={handleEnterDemo} />;
  }

  const rankMeta =
    ACADEMIC_RANKS.find((r) => r.key === demoUser.rank) ?? ACADEMIC_RANKS[ACADEMIC_RANKS.length - 1];
  const userColor = colorForMemberKey(demoUser.id, isDark);

  const doneCount = tasks.filter((t) => t.status === 'done').length;
  const activeCount = tasks.filter((t) => t.status === 'inProgress' || t.status === 'todo').length;
  const reviewCount = tasks.filter((t) => t.status === 'inReview').length;
  const overdueCount = tasks.filter((t) => t.dueDate < todayKey && t.status !== 'done').length;

  const toggleTaskDone = (taskId: string) => {
    setTasks((prev) =>
      prev.map((t) =>
        t.id === taskId ? { ...t, status: t.status === 'done' ? 'todo' : 'done' } : t,
      ),
    );
  };

  const deleteTask = (taskId: string) => {
    setTasks((prev) => prev.filter((t) => t.id !== taskId));
  };

  const handleAddProject = () => {
    if (!newProjectName.trim()) return;
    setProjects((prev) => [
      {
        id: `proj-local-${Date.now()}`,
        name: newProjectName.trim(),
        description: newProjectDesc.trim(),
        createdAt: todayKey,
      },
      ...prev,
    ]);
    setNewProjectName('');
    setNewProjectDesc('');
  };

  const navItems: { id: NavTab; label: string; icon: typeof LayoutDashboard }[] = [
    { id: 'dashboard', label: 'Dashboard', icon: LayoutDashboard },
    { id: 'tasks', label: 'My Tasks', icon: ListTodo },
    { id: 'projects', label: 'Projects', icon: FolderKanban },
    { id: 'schedule', label: 'Schedule', icon: CalendarDays },
    { id: 'team', label: 'Team', icon: Users },
    { id: 'settings', label: 'Settings', icon: Settings },
  ];

  const mobileNavItems = navItems.slice(0, 4);

  const renderTaskRow = (task: TaskItem) => {
    const color = colorForMemberKey(task.ownerId, isDark);
    const isDone = task.status === 'done';
    return (
      <div
        key={task.id}
        className="flex items-start gap-3 rounded-xl border border-slate-200 bg-white p-3.5 transition-colors hover:border-slate-300 dark:border-slate-800 dark:bg-slate-900 dark:hover:border-slate-700"
        style={{ borderLeftWidth: '3px', borderLeftColor: color }}
      >
        <button
          type="button"
          onClick={() => toggleTaskDone(task.id)}
          aria-label={isDone ? 'Reopen task' : 'Mark task done'}
          className={`mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded-full border transition-colors ${
            isDone
              ? 'border-emerald-600 bg-emerald-600 text-white'
              : 'border-slate-300 text-transparent hover:border-blue-600 dark:border-slate-600'
          }`}
        >
          <CheckCircle2 className="h-3.5 w-3.5" />
        </button>
        <button
          type="button"
          onClick={() => setActiveTask(task)}
          className="min-w-0 flex-1 text-left"
        >
          <div className="flex flex-wrap items-center justify-between gap-2">
            <span
              className={`truncate text-sm font-bold text-slate-900 dark:text-slate-100 ${
                isDone ? 'line-through opacity-60' : ''
              }`}
            >
              {task.title}
            </span>
            <span
              className={`rounded-md border px-1.5 py-0.5 text-[11px] font-semibold ${statusBadgeClass(
                task.status,
              )}`}
            >
              {TASK_STATUS_LABELS[task.status]}
            </span>
          </div>
          <div className="mt-1 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-slate-500 tabular-nums dark:text-slate-400">
            <span>{formatReadableDate(fromDateKey(task.dueDate))}</span>
            <span>{task.dueTimeLabel}</span>
            <span>{TASK_PRIORITY_LABELS[task.priority]} priority</span>
            {task.projectName && <span>{task.projectName}</span>}
          </div>
        </button>
      </div>
    );
  };

  return (
    <div className="flex min-h-screen flex-col bg-slate-50 text-slate-900 dark:bg-slate-950 dark:text-slate-100">
      {/* Persistent Local Demo Banner */}
      <div className="border-b border-amber-200 bg-amber-50 px-3 py-1.5 dark:border-amber-900/60 dark:bg-amber-950/50">
        <div className="mx-auto flex max-w-7xl items-center justify-between gap-2">
          <div className="flex min-w-0 items-center gap-2 text-xs font-semibold text-amber-800 dark:text-amber-300">
            <Eye className="h-3.5 w-3.5 shrink-0" />
            <span className="truncate">
              Local demo mode · Not an authenticated session
            </span>
          </div>
          <button
            type="button"
            onClick={handleExitDemo}
            className="shrink-0 rounded-md px-2.5 py-1 text-xs font-bold text-amber-900 transition-colors hover:bg-amber-200/70 dark:text-amber-200 dark:hover:bg-amber-900/60"
          >
            Exit Demo
          </button>
        </div>
      </div>

      {/* Desktop Top Navigation Bar */}
      <header className="hidden border-b border-slate-200 bg-white md:block dark:border-slate-800 dark:bg-slate-900">
        <div className="mx-auto flex h-14 max-w-7xl items-center justify-between gap-4 px-5">
          <div className="flex min-w-0 items-center gap-6">
            <button
              type="button"
              onClick={() => setActiveTab('dashboard')}
              className="flex items-center gap-2 font-extrabold tracking-tight text-slate-900 dark:text-slate-100"
            >
              <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-blue-700 text-white dark:bg-blue-500 dark:text-slate-950">
                <Boxes className="h-4 w-4" />
              </span>
              <span>WTMG</span>
            </button>
            <nav className="flex items-center gap-1 overflow-x-auto">
              {navItems.map((item) => {
                const Icon = item.icon;
                const active = activeTab === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => setActiveTab(item.id)}
                    className={`flex items-center gap-1.5 whitespace-nowrap rounded-lg px-3 py-1.5 text-sm font-semibold transition-colors ${
                      active
                        ? 'bg-blue-50 text-blue-700 dark:bg-blue-950/60 dark:text-blue-300'
                        : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800'
                    }`}
                  >
                    <Icon className="h-4 w-4" />
                    {item.label}
                  </button>
                );
              })}
            </nav>
          </div>
          <div className="flex shrink-0 items-center gap-2.5">
            <button
              type="button"
              onClick={() => setShowCreateTask(true)}
              className="inline-flex items-center gap-1.5 rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-800 dark:bg-blue-500 dark:text-slate-950 dark:hover:bg-blue-400"
            >
              <Plus className="h-3.5 w-3.5" />
              New Task
            </button>
            <div className="flex items-center gap-2 rounded-lg border border-slate-200 px-2 py-1 dark:border-slate-700">
              <span
                className="flex h-6 w-6 items-center justify-center rounded-full text-[10px] font-bold text-white"
                style={{ backgroundColor: userColor }}
              >
                {demoUser.initials}
              </span>
              <span className="text-xs font-semibold text-slate-700 dark:text-slate-200">
                {demoUser.displayName}
              </span>
            </div>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="mx-auto w-full max-w-6xl flex-1 px-2.5 pt-4 pb-24 sm:px-4 md:px-6 md:pb-10">
        {activeTab === 'dashboard' && (
          <div className="space-y-4">
            {/* Local Demo identity banner */}
            <div className="flex flex-wrap items-center justify-between gap-3 rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
              <div className="flex min-w-0 items-center gap-3">
                <div
                  className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full text-sm font-extrabold text-white"
                  style={{ backgroundColor: userColor }}
                >
                  {demoUser.initials}
                </div>
                <div className="min-w-0">
                  <h1 className="truncate text-base font-extrabold text-slate-900 dark:text-slate-100">
                    {demoUser.displayName}
                  </h1>
                  <p className="truncate text-xs text-slate-500 dark:text-slate-400">
                    {rankMeta.shortLabel} · Member · Demo Workspace (Local)
                  </p>
                </div>
              </div>
              <span className="inline-flex items-center gap-1.5 rounded-lg border border-amber-300 bg-amber-50 px-2.5 py-1 text-xs font-bold text-amber-800 dark:border-amber-700/70 dark:bg-amber-950/50 dark:text-amber-300">
                <Eye className="h-3.5 w-3.5" />
                Demo
              </span>
            </div>

            {/* Summary Metrics */}
            <div className="grid grid-cols-2 gap-3 sm:grid-cols-4">
              <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
                <p className="text-xs font-medium text-slate-500 dark:text-slate-400">
                  Total Tasks
                </p>
                <p className="mt-1 text-2xl font-extrabold tabular-nums text-slate-900 dark:text-slate-100">
                  {tasks.length}
                </p>
              </div>
              <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
                <p className="text-xs font-medium text-slate-500 dark:text-slate-400">
                  Active
                </p>
                <p className="mt-1 text-2xl font-extrabold tabular-nums text-blue-700 dark:text-blue-400">
                  {activeCount}
                </p>
              </div>
              <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
                <p className="text-xs font-medium text-slate-500 dark:text-slate-400">
                  Completed
                </p>
                <p className="mt-1 text-2xl font-extrabold tabular-nums text-emerald-700 dark:text-emerald-400">
                  {doneCount}
                </p>
              </div>
              <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
                <p className="text-xs font-medium text-slate-500 dark:text-slate-400">
                  Overdue
                </p>
                <p className="mt-1 text-2xl font-extrabold tabular-nums text-red-700 dark:text-red-400">
                  {overdueCount}
                </p>
              </div>
            </div>

            {/* Home Week Calendar (unchanged week mode, zero overflow) */}
            <CalendarGrid
              mode="week"
              tasks={tasks}
              selectedDate={selectedDate}
              onSelectDate={setSelectedDate}
              onOpenTask={setActiveTask}
              isDark={isDark}
            />

            {/* Quick action row */}
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h2 className="text-sm font-bold text-slate-900 dark:text-slate-100">
                Recent Tasks
              </h2>
              <div className="flex flex-wrap items-center gap-2">
                <button
                  type="button"
                  onClick={() => setActiveTab('tasks')}
                  className="rounded-lg border border-slate-300 px-3 py-1.5 text-xs font-semibold text-slate-700 hover:bg-slate-100 dark:border-slate-700 dark:text-slate-200 dark:hover:bg-slate-800"
                >
                  Open Month Calendar
                </button>
                <button
                  type="button"
                  onClick={() => setShowCreateTask(true)}
                  className="inline-flex items-center gap-1 rounded-lg bg-blue-700 px-3 py-1.5 text-xs font-semibold text-white hover:bg-blue-800 dark:bg-blue-500 dark:text-slate-950 dark:hover:bg-blue-400"
                >
                  <Plus className="h-3.5 w-3.5" />
                  Create New Task
                </button>
              </div>
            </div>

            {tasks.length === 0 ? (
              <div className="rounded-2xl border border-dashed border-slate-300 bg-white p-8 text-center dark:border-slate-700 dark:bg-slate-900">
                <p className="text-sm font-bold text-slate-900 dark:text-slate-100">
                  No local demo tasks yet
                </p>
                <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
                  Add a task to see it on the Home week calendar and the My Tasks month grid.
                </p>
                <button
                  type="button"
                  onClick={() => setShowCreateTask(true)}
                  className="mt-4 inline-flex items-center gap-1.5 rounded-xl bg-blue-700 px-4 py-2 text-xs font-semibold text-white hover:bg-blue-800 dark:bg-blue-500 dark:text-slate-950"
                >
                  <Plus className="h-4 w-4" />
                  Create First Task
                </button>
              </div>
            ) : (
              <div className="space-y-2.5">{tasks.slice(0, 5).map(renderTaskRow)}</div>
            )}
          </div>
        )}

        {activeTab === 'tasks' && (
          <div className="space-y-4">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div>
                <h1 className="text-xl font-extrabold tracking-tight text-slate-900 dark:text-slate-100">
                  My Tasks
                </h1>
                <p className="text-xs text-slate-500 tabular-nums dark:text-slate-400">
                  {selectedDate
                    ? formatReadableDate(fromDateKey(selectedDate))
                    : `${filteredTasks.length} ${filteredTasks.length === 1 ? 'task' : 'tasks'}`}
                </p>
              </div>
              <button
                type="button"
                onClick={() => setShowCreateTask(true)}
                className="inline-flex items-center gap-1.5 rounded-xl bg-blue-700 px-3.5 py-2 text-xs font-semibold text-white hover:bg-blue-800 dark:bg-blue-500 dark:text-slate-950 dark:hover:bg-blue-400"
              >
                <Plus className="h-4 w-4" />
                Create New Task
              </button>
            </div>

            {/* Filters (Status, Priority, Deadline — no Group: Time Flow dropdown) */}
            <div className="flex flex-wrap gap-2">
              <select
                value={statusFilter}
                onChange={(e) => setStatusFilter(e.target.value as TaskStatus | 'all')}
                aria-label="Filter by status"
                className="rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200"
              >
                <option value="all">All statuses</option>
                {(Object.keys(TASK_STATUS_LABELS) as TaskStatus[]).map((k) => (
                  <option key={k} value={k}>
                    {TASK_STATUS_LABELS[k]}
                  </option>
                ))}
              </select>

              <select
                value={priorityFilter}
                onChange={(e) => setPriorityFilter(e.target.value as TaskPriority | 'all')}
                aria-label="Filter by priority"
                className="rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200"
              >
                <option value="all">All priorities</option>
                {(Object.keys(TASK_PRIORITY_LABELS) as TaskPriority[]).map((k) => (
                  <option key={k} value={k}>
                    {TASK_PRIORITY_LABELS[k]}
                  </option>
                ))}
              </select>

              <select
                value={deadlineFilter}
                onChange={(e) => setDeadlineFilter(e.target.value as DeadlineFilter)}
                aria-label="Filter by deadline"
                className="rounded-xl border border-slate-200 bg-white px-3 py-1.5 text-xs font-semibold text-slate-700 dark:border-slate-700 dark:bg-slate-900 dark:text-slate-200"
              >
                <option value="all">All deadlines</option>
                <option value="overdue">Overdue</option>
                <option value="today">Due today</option>
                <option value="upcoming">Upcoming</option>
              </select>
            </div>

            {/* Full Google Calendar–style 7-column Monday–Sunday month grid */}
            <CalendarGrid
              mode="month"
              tasks={tasks}
              selectedDate={selectedDate}
              onSelectDate={setSelectedDate}
              onOpenTask={setActiveTask}
              isDark={isDark}
            />

            {/* Matching task count & clear selected date */}
            <div className="flex flex-wrap items-center justify-between gap-2">
              <div className="flex flex-wrap items-center gap-2">
                <span className="text-xs font-semibold text-slate-600 tabular-nums dark:text-slate-300">
                  {filteredTasks.length} matching {filteredTasks.length === 1 ? 'task' : 'tasks'}
                </span>
                {selectedDate && (
                  <button
                    type="button"
                    onClick={() => setSelectedDate(null)}
                    className="inline-flex items-center gap-1 rounded-md border border-blue-200 bg-blue-50 px-2 py-0.5 text-xs font-semibold text-blue-700 dark:border-blue-800 dark:bg-blue-950/60 dark:text-blue-300"
                  >
                    {formatReadableDate(fromDateKey(selectedDate))}
                    <X className="h-3 w-3" />
                  </button>
                )}
              </div>
              {(statusFilter !== 'all' ||
                priorityFilter !== 'all' ||
                deadlineFilter !== 'all' ||
                selectedDate !== null) && (
                <button
                  type="button"
                  onClick={() => {
                    setStatusFilter('all');
                    setPriorityFilter('all');
                    setDeadlineFilter('all');
                    setSelectedDate(null);
                  }}
                  className="text-xs font-semibold text-blue-700 hover:underline dark:text-blue-400"
                >
                  Reset Filters
                </button>
              )}
            </div>

            {/* Workload summary */}
            {filteredTasks.length > 0 && (
              <div className="rounded-2xl border border-slate-200 bg-white p-3.5 dark:border-slate-800 dark:bg-slate-900">
                <div className="mb-2 flex flex-wrap gap-x-4 gap-y-1 text-xs font-semibold text-slate-600 tabular-nums dark:text-slate-300">
                  <span>Done: {doneCount}</span>
                  <span>Active: {activeCount}</span>
                  <span>Review: {reviewCount}</span>
                  <span>Overdue: {overdueCount}</span>
                </div>
                <div className="flex h-2 w-full overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800">
                  <div
                    className="bg-emerald-600"
                    style={{ width: `${(doneCount / Math.max(tasks.length, 1)) * 100}%` }}
                  />
                  <div
                    className="bg-blue-600"
                    style={{ width: `${(activeCount / Math.max(tasks.length, 1)) * 100}%` }}
                  />
                  <div
                    className="bg-amber-500"
                    style={{ width: `${(reviewCount / Math.max(tasks.length, 1)) * 100}%` }}
                  />
                  <div
                    className="bg-red-600"
                    style={{ width: `${(overdueCount / Math.max(tasks.length, 1)) * 100}%` }}
                  />
                </div>
              </div>
            )}

            {/* Task List */}
            {filteredTasks.length === 0 ? (
              <div className="rounded-2xl border border-dashed border-slate-300 bg-white p-8 text-center dark:border-slate-700 dark:bg-slate-900">
                <p className="text-sm font-bold text-slate-900 dark:text-slate-100">
                  No matching tasks
                </p>
                <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
                  Create a new task or adjust your active filters and date.
                </p>
              </div>
            ) : (
              <div className="space-y-2.5">{filteredTasks.map(renderTaskRow)}</div>
            )}
          </div>
        )}

        {activeTab === 'projects' && (
          <div className="space-y-4">
            <h1 className="text-xl font-extrabold tracking-tight text-slate-900 dark:text-slate-100">
              Projects
            </h1>
            <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
              <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-3">
                <input
                  type="text"
                  value={newProjectName}
                  onChange={(e) => setNewProjectName(e.target.value)}
                  placeholder="Project name"
                  className="rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 dark:border-slate-700 dark:bg-slate-950 dark:text-slate-100"
                />
                <input
                  type="text"
                  value={newProjectDesc}
                  onChange={(e) => setNewProjectDesc(e.target.value)}
                  placeholder="Short description"
                  className="rounded-xl border border-slate-300 bg-white px-3 py-2 text-sm text-slate-900 dark:border-slate-700 dark:bg-slate-950 dark:text-slate-100"
                />
                <button
                  type="button"
                  onClick={handleAddProject}
                  className="rounded-xl bg-blue-700 px-4 py-2 text-sm font-semibold text-white hover:bg-blue-800 dark:bg-blue-500 dark:text-slate-950"
                >
                  Add Local Project
                </button>
              </div>
            </div>
            {projects.length === 0 ? (
              <div className="rounded-2xl border border-dashed border-slate-300 bg-white p-8 text-center dark:border-slate-700 dark:bg-slate-900">
                <p className="text-sm font-bold text-slate-900 dark:text-slate-100">
                  No local demo projects yet
                </p>
              </div>
            ) : (
              <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
                {projects.map((p) => (
                  <div
                    key={p.id}
                    className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900"
                  >
                    <h3 className="text-sm font-bold text-slate-900 dark:text-slate-100">
                      {p.name}
                    </h3>
                    {p.description && (
                      <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
                        {p.description}
                      </p>
                    )}
                    <p className="mt-2 text-[11px] text-slate-400 tabular-nums">
                      Created {formatReadableDate(fromDateKey(p.createdAt))}
                    </p>
                  </div>
                ))}
              </div>
            )}
          </div>
        )}

        {activeTab === 'schedule' && (
          <div className="space-y-4">
            <h1 className="text-xl font-extrabold tracking-tight text-slate-900 dark:text-slate-100">
              Schedule
            </h1>
            <CalendarGrid
              mode="month"
              tasks={tasks}
              selectedDate={selectedDate}
              onSelectDate={setSelectedDate}
              onOpenTask={setActiveTask}
              isDark={isDark}
            />
          </div>
        )}

        {activeTab === 'team' && (
          <div className="space-y-4">
            <h1 className="text-xl font-extrabold tracking-tight text-slate-900 dark:text-slate-100">
              Research Team
            </h1>
            <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
              <div className="flex items-center gap-3">
                <div
                  className="flex h-10 w-10 items-center justify-center rounded-full text-sm font-bold text-white"
                  style={{ backgroundColor: userColor }}
                >
                  {demoUser.initials}
                </div>
                <div className="min-w-0 flex-1">
                  <p className="truncate text-sm font-bold text-slate-900 dark:text-slate-100">
                    {demoUser.displayName}
                  </p>
                  <p className="truncate text-xs text-slate-500 dark:text-slate-400">
                    {demoUser.email} · {rankMeta.label}
                  </p>
                </div>
                <span className="rounded-md border border-amber-200 bg-amber-50 px-2 py-0.5 text-[11px] font-semibold text-amber-800 dark:border-amber-800 dark:bg-amber-950/60 dark:text-amber-300">
                  Demo
                </span>
              </div>
              <p className="mt-3 text-xs text-slate-500 dark:text-slate-400">
                Member management and approvals require an authenticated workspace server.
              </p>
            </div>
          </div>
        )}

        {activeTab === 'settings' && (
          <div className="space-y-4">
            <h1 className="text-xl font-extrabold tracking-tight text-slate-900 dark:text-slate-100">
              Settings
            </h1>

            {/* Account summary */}
            <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
              <h2 className="text-sm font-bold text-slate-900 dark:text-slate-100">
                Account
              </h2>
              <p className="mt-1 text-xs text-slate-500 dark:text-slate-400">
                {demoUser.displayName} · {demoUser.email}
              </p>
              <div className="mt-3 flex flex-wrap gap-2">
                <span className="rounded-md border border-amber-200 bg-amber-50 px-2 py-0.5 text-xs font-semibold text-amber-800 dark:border-amber-800 dark:bg-amber-950/60 dark:text-amber-300">
                  {demoUser.accountStatusLabel}
                </span>
                <span className="rounded-md border border-amber-200 bg-amber-50 px-2 py-0.5 text-xs font-semibold text-amber-800 dark:border-amber-800 dark:bg-amber-950/60 dark:text-amber-300">
                  {demoUser.verificationLabel}
                </span>
                <span className="rounded-md border border-blue-200 bg-blue-50 px-2 py-0.5 text-xs font-semibold text-blue-700 dark:border-blue-800 dark:bg-blue-950/60 dark:text-blue-300">
                  Rank: {rankMeta.label}
                </span>
              </div>
              <p className="mt-3 text-xs text-slate-500 dark:text-slate-400">
                Mode: Local demo session (not authenticated, no server connected, no admin
                privileges).
              </p>
              <button
                type="button"
                onClick={handleExitDemo}
                className="mt-4 inline-flex items-center gap-1.5 rounded-xl border border-red-200 px-3.5 py-2 text-xs font-bold text-red-700 hover:bg-red-50 dark:border-red-900 dark:text-red-400 dark:hover:bg-red-950/50"
              >
                <LogOut className="h-4 w-4" />
                Exit Demo Mode
              </button>
            </div>

            {/* Theme preference */}
            <div className="rounded-2xl border border-slate-200 bg-white p-4 dark:border-slate-800 dark:bg-slate-900">
              <h2 className="mb-2.5 text-sm font-bold text-slate-900 dark:text-slate-100">
                Appearance
              </h2>
              <div className="grid grid-cols-3 gap-1 rounded-xl border border-slate-200 bg-slate-100 p-1 dark:border-slate-700 dark:bg-slate-800">
                {(['system', 'light', 'dark'] as ThemePreference[]).map((mode) => (
                  <button
                    key={mode}
                    type="button"
                    onClick={() => setThemePref(mode)}
                    className={`rounded-lg py-1.5 text-xs font-semibold capitalize transition-colors ${
                      themePref === mode
                        ? 'bg-white text-slate-900 shadow-xs dark:bg-slate-900 dark:text-slate-100'
                        : 'text-slate-500 hover:text-slate-700 dark:text-slate-400 dark:hover:text-slate-200'
                    }`}
                  >
                    {mode}
                  </button>
                ))}
              </div>
            </div>
          </div>
        )}
      </main>

      {/* Mobile Bottom Navigation Bar */}
      <nav className="fixed inset-x-0 bottom-0 z-40 border-t border-slate-200 bg-white px-2 py-1.5 md:hidden dark:border-slate-800 dark:bg-slate-900">
        <div className="grid grid-cols-5 items-center gap-1">
          {mobileNavItems.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => setActiveTab(item.id)}
                className={`flex flex-col items-center gap-0.5 rounded-lg py-1 text-[10px] font-semibold transition-colors ${
                  active
                    ? 'text-blue-700 dark:text-blue-400'
                    : 'text-slate-500 dark:text-slate-400'
                }`}
              >
                <Icon className="h-4 w-4" />
                <span className="truncate">{item.label}</span>
              </button>
            );
          })}
          <button
            type="button"
            onClick={() => setActiveTab('settings')}
            className={`flex flex-col items-center gap-0.5 rounded-lg py-1 text-[10px] font-semibold transition-colors ${
              activeTab === 'settings' || activeTab === 'team'
                ? 'text-blue-700 dark:text-blue-400'
                : 'text-slate-500 dark:text-slate-400'
            }`}
          >
            <Settings className="h-4 w-4" />
            <span className="truncate">Settings</span>
          </button>
        </div>
      </nav>

      {showCreateTask && (
        <CreateTaskModal
          initialDate={selectedDate}
          assigneeName={demoUser.displayName}
          ownerId={demoUser.id}
          onClose={() => setShowCreateTask(false)}
          onCreate={(task) => setTasks((prev) => [task, ...prev])}
        />
      )}

      {activeTask && (
        <TaskDetailModal
          task={activeTask}
          onClose={() => setActiveTask(null)}
          onToggleDone={toggleTaskDone}
          onDelete={deleteTask}
        />
      )}
    </div>
  );
}
