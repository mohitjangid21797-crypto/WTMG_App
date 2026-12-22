import React, { useMemo, useState } from 'react';
import {
  AlertCircle,
  CalendarDays,
  CheckCircle2,
  Clock,
  Layers,
  LayoutDashboard,
  ListTodo,
  LogOut,
  Plus,
  Users,
} from 'lucide-react';
import { CalendarGrid } from './components/CalendarGrid';
import { SignInView } from './components/SignInView';
import { TaskModal } from './components/TaskModals';
import {
  getInitials,
  getRankLabel,
  type AcademicRankKey,
  type AppView,
  type PendingNotice,
  type TaskStatus,
  type WorkspaceTask,
  type WorkspaceUser,
} from './types';
import {
  createInitialDemoTasks,
  DEMO_TEAM_MEMBERS,
  formatShortDate,
  toDateKey,
} from './utils/calendar';

export const App: React.FC = () => {
  const today = useMemo(() => new Date(), []);
  const todayKey = useMemo(() => toDateKey(today), [today]);

  const [user, setUser] = useState<WorkspaceUser | null>(null);
  const [view, setView] = useState<AppView>('dashboard');
  const [tasks, setTasks] = useState<WorkspaceTask[]>(() => createInitialDemoTasks(today));
  const [monthAnchor, setMonthAnchor] = useState<Date>(() => new Date(today.getFullYear(), today.getMonth(), 1));
  const [selectedDate, setSelectedDate] = useState<string>(todayKey);
  const [taskFilter, setTaskFilter] = useState<'all' | TaskStatus>('all');
  const [editingTask, setEditingTask] = useState<WorkspaceTask | null>(null);
  const [modalOpen, setModalOpen] = useState(false);
  const [pendingNotice, setPendingNotice] = useState<PendingNotice | null>(null);

  const membersById = useMemo(() => {
    const map: Record<string, { id: string; displayName: string; color: string }> = {};
    for (const m of DEMO_TEAM_MEMBERS) {
      map[m.id] = { id: m.id, displayName: m.displayName, color: m.color };
    }
    if (user) {
      map[user.id] = { id: user.id, displayName: user.displayName, color: user.avatarColor };
    }
    return map;
  }, [user]);

  const assignableMembers = useMemo(() => {
    const list: Array<{ id: string; displayName: string }> = [];
    if (user) list.push({ id: user.id, displayName: `${user.displayName} (You)` });
    for (const m of DEMO_TEAM_MEMBERS) {
      list.push({ id: m.id, displayName: m.displayName });
    }
    return list;
  }, [user]);

  const handleEnterDemo = (input: {
    displayName?: string;
    email?: string;
    academicRank?: AcademicRankKey;
  }) => {
    const name = input.displayName?.trim() || 'Demo Researcher';
    const email = input.email?.trim() || 'demo.local@example.invalid';
    const rank = input.academicRank || 'phd';
    setUser({
      id: 'usr-demo-local',
      displayName: name,
      email,
      academicRank: rank,
      isDemo: true,
      emailVerified: false,
      isAdmin: false,
      avatarColor: '#0F766E',
      initials: getInitials(name),
    });
    setPendingNotice(null);
    setView('dashboard');
  };

  const handleRealLogin = async (): Promise<{ ok: boolean; error?: string }> => {
    return {
      ok: false,
      error:
        'Workspace server URL is not configured in this preview. Start the backend server or choose "Enter Demo Dashboard" below.',
    };
  };

  const handleRealSignUp = async (input: {
    displayName: string;
    email: string;
    password: string;
    mobileNumber: string;
    academicRank: AcademicRankKey;
    note: string;
  }): Promise<{ ok: boolean; error?: string; pending?: PendingNotice }> => {
    const notice: PendingNotice = {
      type: 'pending_approval',
      email: input.email,
      mobileNumber: input.mobileNumber || undefined,
      requestedRank: input.academicRank,
      approverLabel: 'Configured Backend Approver',
      mailConfigured: false,
      emailSent: false,
      message:
        'No workspace server or email provider is configured in this browser preview, so no approval email was sent. Run the WTMG backend (server/) with SMTP or Gmail API configured to send real approval emails.',
    };
    setPendingNotice(notice);
    return { ok: true, pending: notice };
  };

  const handleSaveTask = (payload: Omit<WorkspaceTask, 'id'> & { id?: string }) => {
    if (payload.id) {
      setTasks((prev) => prev.map((t) => (t.id === payload.id ? { ...payload, id: payload.id! } : t)));
    } else {
      const next: WorkspaceTask = {
        ...payload,
        id: `tsk-${Date.now().toString(36)}`,
      };
      setTasks((prev) => [next, ...prev]);
    }
  };

  const handleDeleteTask = (taskId: string) => {
    setTasks((prev) => prev.filter((t) => t.id !== taskId));
  };

  const handleToggleDone = (taskId: string) => {
    setTasks((prev) =>
      prev.map((t) =>
        t.id === taskId ? { ...t, status: t.status === 'done' ? 'todo' : 'done' } : t,
      ),
    );
  };

  if (!user) {
    return (
      <SignInView
        onEnterDemo={handleEnterDemo}
        onRealLogin={handleRealLogin}
        onRealSignUp={handleRealSignUp}
        pendingNotice={pendingNotice}
        onClearPending={() => setPendingNotice(null)}
      />
    );
  }

  const totalCount = tasks.length;
  const doneCount = tasks.filter((t) => t.status === 'done').length;
  const inProgressCount = tasks.filter((t) => t.status === 'in_progress').length;
  const overdueTasks = tasks.filter((t) => t.status !== 'done' && t.dueDate < todayKey);
  const reviewsAwaiting = tasks.filter((t) => t.status === 'in_review' || t.reviewPending);
  const completionPct = totalCount === 0 ? 0 : Math.round((doneCount / totalCount) * 100);

  const filteredTasks = tasks.filter((t) => (taskFilter === 'all' ? true : t.status === taskFilter));
  const selectedDayTasks = tasks.filter((t) => t.dueDate === selectedDate);

  const navItems: Array<{ id: AppView; label: string; icon: React.ReactNode }> = [
    { id: 'dashboard', label: 'Dashboard', icon: <LayoutDashboard className="w-4 h-4" /> },
    { id: 'tasks', label: 'My Tasks', icon: <ListTodo className="w-4 h-4" /> },
    { id: 'calendar', label: 'Schedule', icon: <CalendarDays className="w-4 h-4" /> },
    { id: 'team', label: 'Team', icon: <Users className="w-4 h-4" /> },
  ];

  const openNewTask = (defaultDue?: string) => {
    if (defaultDue) setSelectedDate(defaultDue);
    setEditingTask(null);
    setModalOpen(true);
  };

  const openEditTask = (task: WorkspaceTask) => {
    setEditingTask(task);
    setModalOpen(true);
  };

  const prevMonth = () =>
    setMonthAnchor((d) => new Date(d.getFullYear(), d.getMonth() - 1, 1));
  const nextMonth = () =>
    setMonthAnchor((d) => new Date(d.getFullYear(), d.getMonth() + 1, 1));
  const goToday = () => {
    setMonthAnchor(new Date(today.getFullYear(), today.getMonth(), 1));
    setSelectedDate(todayKey);
  };

  return (
    <div className="min-h-screen flex flex-col bg-slate-50 dark:bg-slate-950 text-slate-900 dark:text-slate-100">
      {/* Local demo mode banner */}
      {user.isDemo && (
        <div className="bg-amber-50 dark:bg-amber-950/50 border-b border-amber-200 dark:border-amber-800 px-3 sm:px-6 py-2 flex flex-wrap items-center justify-between gap-2 text-xs text-amber-900 dark:text-amber-200">
          <span className="font-medium">
            Local demo mode · Not an authenticated session · Details unverified
          </span>
          <button
            type="button"
            onClick={() => setUser(null)}
            className="inline-flex items-center gap-1 font-semibold underline underline-offset-2 hover:opacity-80"
          >
            <LogOut className="w-3.5 h-3.5" />
            Exit Demo
          </button>
        </div>
      )}

      <div className="flex-1 flex flex-col md:flex-row min-w-0">
        {/* Desktop sidebar */}
        <aside className="hidden md:flex md:w-56 shrink-0 flex-col border-r border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-4">
          <div className="flex items-center gap-2.5 mb-6 px-1">
            <div className="w-8 h-8 rounded-lg bg-[#0A6670] text-white flex items-center justify-center">
              <Layers className="w-4 h-4" />
            </div>
            <div className="min-w-0">
              <p className="text-sm font-bold leading-tight truncate">WTMG</p>
              <p className="text-[11px] text-slate-500 dark:text-slate-400 truncate">
                {getRankLabel(user.academicRank)}
              </p>
            </div>
          </div>
          <nav className="space-y-1 flex-1">
            {navItems.map((item) => (
              <button
                key={item.id}
                type="button"
                onClick={() => setView(item.id)}
                className={`w-full flex items-center gap-2.5 px-3 py-2 rounded-xl text-sm font-medium transition-colors ${
                  view === item.id
                    ? 'bg-[#0A6670]/10 text-[#0A6670] dark:bg-teal-900/30 dark:text-teal-300 font-semibold'
                    : 'text-slate-600 dark:text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800'
                }`}
              >
                {item.icon}
                {item.label}
              </button>
            ))}
          </nav>
          <div className="pt-4 border-t border-slate-200 dark:border-slate-800">
            <div className="flex items-center gap-2.5 px-1">
              <div
                className="w-8 h-8 rounded-full text-white text-xs font-bold flex items-center justify-center shrink-0"
                style={{ backgroundColor: user.avatarColor }}
              >
                {user.initials}
              </div>
              <div className="min-w-0">
                <p className="text-xs font-semibold truncate">{user.displayName}</p>
                <p className="text-[11px] text-slate-500 dark:text-slate-400 truncate">
                  {user.isDemo ? 'Demo' : user.email}
                </p>
              </div>
            </div>
          </div>
        </aside>

        {/* Main content */}
        <main className="flex-1 min-w-0 pb-20 md:pb-8">
          <div className="max-w-6xl mx-auto px-3 sm:px-6 py-4 sm:py-6 space-y-5">
            {/* Top header bar */}
            <header className="flex flex-wrap items-center justify-between gap-3">
              <div className="min-w-0">
                <h2 className="text-lg sm:text-xl font-bold tracking-tight truncate">
                  {view === 'dashboard'
                    ? 'Dashboard'
                    : view === 'tasks'
                      ? 'My Tasks'
                      : view === 'calendar'
                        ? 'Schedule Calendar'
                        : 'Team Hierarchy'}
                </h2>
                <p className="text-xs text-slate-500 dark:text-slate-400 truncate">
                  {user.displayName} · {getRankLabel(user.academicRank)}
                </p>
              </div>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => openNewTask()}
                  className="inline-flex items-center gap-1.5 px-3 py-2 rounded-xl bg-[#0A6670] text-white text-xs font-semibold hover:bg-[#08535B] transition-colors"
                >
                  <Plus className="w-4 h-4" />
                  Add Task
                </button>
              </div>
            </header>

            {/* DASHBOARD VIEW (no weekly calendar card) */}
            {view === 'dashboard' && (
              <div className="space-y-5">
                <div className="grid grid-cols-2 lg:grid-cols-4 gap-3 sm:gap-4">
                  <StatCard label="Total Tasks" value={String(totalCount)} accent="text-slate-900 dark:text-slate-100" />
                  <StatCard label="In Progress" value={String(inProgressCount)} accent="text-blue-600 dark:text-blue-400" />
                  <StatCard label="Completed" value={`${completionPct}%`} accent="text-emerald-600 dark:text-emerald-400" />
                  <StatCard label="Overdue" value={String(overdueTasks.length)} accent="text-rose-600 dark:text-rose-400" />
                </div>

                {/* Progress bar card */}
                <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-4 sm:p-5">
                  <div className="flex items-center justify-between mb-2">
                    <h3 className="text-sm font-bold">Project Progress</h3>
                    <span className="text-xs font-semibold text-slate-500 dark:text-slate-400">
                      {doneCount} of {totalCount} done
                    </span>
                  </div>
                  <div className="h-2.5 w-full rounded-full bg-slate-100 dark:bg-slate-800 overflow-hidden">
                    <div
                      className="h-full rounded-full bg-[#0A6670] transition-all"
                      style={{ width: `${completionPct}%` }}
                    />
                  </div>
                </div>

                {/* Overdue & Reviews Awaiting */}
                <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
                  <TaskSectionCard
                    title={`Overdue Tasks (${overdueTasks.length})`}
                    emptyText="All caught up — no overdue tasks."
                    icon={<AlertCircle className="w-4 h-4 text-rose-500" />}
                    tasks={overdueTasks}
                    membersById={membersById}
                    onToggleDone={handleToggleDone}
                    onOpenTask={openEditTask}
                  />
                  <TaskSectionCard
                    title={`Reviews Awaiting (${reviewsAwaiting.length})`}
                    emptyText="No reviews awaiting your action."
                    icon={<Clock className="w-4 h-4 text-amber-500" />}
                    tasks={reviewsAwaiting}
                    membersById={membersById}
                    onToggleDone={handleToggleDone}
                    onOpenTask={openEditTask}
                  />
                </div>

                {/* Recent Activity / All Active Tasks */}
                <TaskSectionCard
                  title="Active Tasks"
                  emptyText="No active tasks yet. Click Add Task to create one."
                  icon={<CheckCircle2 className="w-4 h-4 text-[#0A6670]" />}
                  tasks={tasks.slice(0, 6)}
                  membersById={membersById}
                  onToggleDone={handleToggleDone}
                  onOpenTask={openEditTask}
                />
              </div>
            )}

            {/* MY TASKS VIEW (complete Monday–Sunday month grid, no Group: Time Flow dropdown) */}
            {view === 'tasks' && (
              <div className="space-y-5 min-w-0">
                <CalendarGrid
                  monthAnchor={monthAnchor}
                  selectedDate={selectedDate}
                  tasks={tasks}
                  membersById={membersById}
                  onPrevMonth={prevMonth}
                  onNextMonth={nextMonth}
                  onToday={goToday}
                  onSelectDate={setSelectedDate}
                  onTaskClick={openEditTask}
                />

                {/* Status filter pills (no Group: Time Flow dropdown) */}
                <div className="flex flex-wrap items-center justify-between gap-3">
                  <div className="flex flex-wrap gap-1.5">
                    {(
                      [
                        ['all', 'All'],
                        ['todo', 'To Do'],
                        ['in_progress', 'In Progress'],
                        ['in_review', 'In Review'],
                        ['done', 'Done'],
                      ] as Array<['all' | TaskStatus, string]>
                    ).map(([key, label]) => (
                      <button
                        key={key}
                        type="button"
                        onClick={() => setTaskFilter(key)}
                        className={`px-3 py-1.5 rounded-lg text-xs font-semibold border transition-colors ${
                          taskFilter === key
                            ? 'bg-[#0A6670] border-[#0A6670] text-white'
                            : 'bg-white dark:bg-slate-900 border-slate-200 dark:border-slate-700 text-slate-600 dark:text-slate-300 hover:bg-slate-50 dark:hover:bg-slate-800'
                        }`}
                      >
                        {label}
                      </button>
                    ))}
                  </div>
                  <span className="text-xs text-slate-500 dark:text-slate-400">
                    Workload: {doneCount}/{totalCount} completed
                  </span>
                </div>

                <TaskSectionCard
                  title={`Tasks (${filteredTasks.length})`}
                  emptyText="No tasks match this filter."
                  tasks={filteredTasks}
                  membersById={membersById}
                  onToggleDone={handleToggleDone}
                  onOpenTask={openEditTask}
                />
              </div>
            )}

            {/* DEDICATED SCHEDULE CALENDAR VIEW */}
            {view === 'calendar' && (
              <div className="space-y-5 min-w-0">
                <CalendarGrid
                  monthAnchor={monthAnchor}
                  selectedDate={selectedDate}
                  tasks={tasks}
                  membersById={membersById}
                  onPrevMonth={prevMonth}
                  onNextMonth={nextMonth}
                  onToday={goToday}
                  onSelectDate={setSelectedDate}
                  onTaskClick={openEditTask}
                />
                <TaskSectionCard
                  title={`Due on ${formatShortDate(selectedDate)} (${selectedDayTasks.length})`}
                  emptyText="No tasks scheduled for this date."
                  tasks={selectedDayTasks}
                  membersById={membersById}
                  onToggleDone={handleToggleDone}
                  onOpenTask={openEditTask}
                />
              </div>
            )}

            {/* TEAM VIEW */}
            {view === 'team' && (
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3 sm:gap-4">
                {DEMO_TEAM_MEMBERS.map((member) => (
                  <div
                    key={member.id}
                    className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-4 flex items-center gap-3"
                  >
                    <div
                      className="w-10 h-10 rounded-full text-white text-sm font-bold flex items-center justify-center shrink-0"
                      style={{ backgroundColor: member.color }}
                    >
                      {member.initials}
                    </div>
                    <div className="min-w-0">
                      <p className="text-sm font-bold truncate">{member.displayName}</p>
                      <p className="text-xs text-slate-500 dark:text-slate-400 truncate">
                        {getRankLabel(member.academicRank)} · {member.focus}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </main>
      </div>

      {/* Mobile bottom navigation */}
      <nav className="md:hidden fixed bottom-0 inset-x-0 z-40 grid grid-cols-4 border-t border-slate-200 dark:border-slate-800 bg-white/95 dark:bg-slate-900/95 backdrop-blur">
        {navItems.map((item) => (
          <button
            key={item.id}
            type="button"
            onClick={() => setView(item.id)}
            className={`flex flex-col items-center justify-center gap-1 py-2.5 text-[11px] font-medium ${
              view === item.id
                ? 'text-[#0A6670] dark:text-teal-400 font-semibold'
                : 'text-slate-500 dark:text-slate-400'
            }`}
          >
            {item.icon}
            <span>{item.label}</span>
          </button>
        ))}
      </nav>

      {modalOpen && (
        <TaskModal
          initialTask={editingTask}
          defaultDate={selectedDate}
          members={assignableMembers}
          onSave={handleSaveTask}
          onDelete={handleDeleteTask}
          onClose={() => setModalOpen(false)}
        />
      )}
    </div>
  );
};

const StatCard: React.FC<{ label: string; value: string; accent: string }> = ({
  label,
  value,
  accent,
}) => (
  <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-4">
    <p className="text-xs font-medium text-slate-500 dark:text-slate-400">{label}</p>
    <p className={`text-2xl font-bold mt-1 tabular-nums ${accent}`}>{value}</p>
  </div>
);

const TaskSectionCard: React.FC<{
  title: string;
  emptyText: string;
  icon?: React.ReactNode;
  tasks: WorkspaceTask[];
  membersById: Record<string, { displayName: string; color: string }>;
  onToggleDone: (taskId: string) => void;
  onOpenTask: (task: WorkspaceTask) => void;
}> = ({ title, emptyText, icon, tasks, membersById, onToggleDone, onOpenTask }) => (
  <section className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-4 sm:p-5">
    <div className="flex items-center gap-2 mb-3">
      {icon}
      <h3 className="text-sm font-bold">{title}</h3>
    </div>
    {tasks.length === 0 ? (
      <p className="text-xs text-slate-500 dark:text-slate-400 py-2">{emptyText}</p>
    ) : (
      <div className="divide-y divide-slate-100 dark:divide-slate-800">
        {tasks.map((task) => {
          const owner = membersById[task.assigneeId];
          const color = owner?.color ?? '#0A6670';
          return (
            <div
              key={task.id}
              className="flex items-start gap-3 py-2.5 first:pt-0 last:pb-0 min-w-0"
            >
              <button
                type="button"
                onClick={() => onToggleDone(task.id)}
                aria-label={task.status === 'done' ? 'Mark incomplete' : 'Mark complete'}
                className={`mt-0.5 w-5 h-5 rounded-full border-2 flex items-center justify-center shrink-0 transition-colors ${
                  task.status === 'done'
                    ? 'bg-emerald-600 border-emerald-600 text-white'
                    : 'border-slate-300 dark:border-slate-600 hover:border-[#0A6670]'
                }`}
              >
                {task.status === 'done' && <CheckCircle2 className="w-3.5 h-3.5" />}
              </button>
              <button
                type="button"
                onClick={() => onOpenTask(task)}
                className="flex-1 min-w-0 text-left"
              >
                <p
                  className={`text-sm font-semibold truncate ${
                    task.status === 'done' ? 'line-through text-slate-400' : ''
                  }`}
                >
                  {task.title}
                </p>
                <div className="flex flex-wrap items-center gap-x-2 gap-y-0.5 text-[11px] text-slate-500 dark:text-slate-400 mt-0.5">
                  <span className="inline-flex items-center gap-1">
                    <span
                      className="w-2 h-2 rounded-full shrink-0"
                      style={{ backgroundColor: color }}
                    />
                    {owner?.displayName ?? 'Member'}
                  </span>
                  <span>·</span>
                  <span>{formatShortDate(task.dueDate)}</span>
                  <span>·</span>
                  <span>{task.projectLabel}</span>
                </div>
              </button>
            </div>
          );
        })}
      </div>
    )}
  </section>
);

export default App;
