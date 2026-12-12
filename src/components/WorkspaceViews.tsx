import React, { useMemo, useState } from 'react';
import {
  ArrowLeft,
  ArrowLeftRight,
  Calendar,
  CheckCircle2,
  Edit3,
  FileText,
  FolderKanban,
  Link2,
  ListTodo,
  Lock,
  MessageSquare,
  Paperclip,
  Plus,
  Search,
  ShieldAlert,
  Sparkles,
  Users,
  X,
} from 'lucide-react';
import { DEMO_TODAY } from '../data/demo/demoData';
import {
  ACADEMIC_RANK_LABELS,
  AcademicRank,
  AdminRole,
  REVIEW_DECISION_LABELS,
  ReviewDecision,
  TASK_PRIORITY_LABELS,
  TASK_STATUS_LABELS,
  Task,
  TaskPriority,
  TaskStatus,
  WorkList,
} from '../data/models/types';
import { isSeniorAcademicRank } from '../data/visibility';
import { useAppState } from '../state/AppStateContext';
import {
  EmptyState,
  PriorityLabel,
  RestrictedIndicator,
  SectionHeader,
  StatusLabel,
  UserAvatar,
} from './ui/Primitives';

const TaskCardRow: React.FC<{ task: Task }> = ({ task }) => {
  const { navigate, categoriesById, listsById, usersById } = useAppState();
  const category = categoriesById[task.categoryId];
  const list = listsById[task.listId];
  const assignee = task.assigneeIds[0] ? usersById[task.assigneeIds[0]] : undefined;
  const isOverdue = task.status !== 'done' && task.dueDate < DEMO_TODAY;

  return (
    <button
      type="button"
      onClick={() => navigate('task-detail', { taskId: task.id })}
      className="w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400 dark:hover:border-blue-600 transition-colors"
    >
      <div className="flex items-start justify-between gap-2.5">
        <div className="min-w-0 flex-1">
          <div className="flex items-start gap-2">
            <h3 className="text-sm font-semibold text-slate-900 dark:text-slate-100 leading-snug line-clamp-2">
              {task.title}
            </h3>
            {task.restricted && (
              <span
                title="Restricted task"
                className="shrink-0 p-1 rounded-md bg-amber-100 dark:bg-amber-950/60 text-amber-700 dark:text-amber-300"
              >
                <Lock className="w-3.5 h-3.5" />
              </span>
            )}
          </div>
          <p className="mt-1 text-xs text-slate-500 dark:text-slate-400 truncate">
            {[category?.name, list?.name].filter(Boolean).join(' · ')}
            {task.subtasks.length > 0 &&
              ` · ${task.subtasks.filter((s) => s.completed).length}/${task.subtasks.length} subtasks`}
          </p>
        </div>
      </div>

      <div className="mt-2.5 flex items-center justify-between gap-2">
        <div className="flex flex-wrap items-center gap-2">
          <StatusLabel status={task.status} />
          <PriorityLabel priority={task.priority} />
        </div>
        {assignee && <UserAvatar user={assignee} size="sm" />}
      </div>

      <div className="mt-2.5 h-1 rounded-full bg-slate-100 dark:bg-slate-800 overflow-hidden">
        <div
          className="h-full bg-blue-600 transition-all"
          style={{ width: `${task.progress}%` }}
        />
      </div>

      <div className="mt-2 flex items-center justify-between text-[11px] tabular-nums">
        <span
          className={
            isOverdue
              ? 'text-red-600 dark:text-red-400 font-semibold'
              : 'text-slate-500 dark:text-slate-400'
          }
        >
          Due {task.dueDate} · {task.dueTime}
          {isOverdue ? ' (Overdue)' : ''}
        </span>
        <span className="font-semibold text-slate-600 dark:text-slate-300">
          {task.progress}%
        </span>
      </div>
    </button>
  );
};

export const RoleBanner: React.FC = () => {
  const {
    users,
    currentUser,
    switchDemoUser,
    setSimulatedRank,
    toggleSimulatedAdminRole,
  } = useAppState();
  const [sheetOpen, setSheetOpen] = useState(false);

  const adminText =
    currentUser.adminRoles.length === 0
      ? 'No admin role'
      : currentUser.adminRoles.map((r) => r.replace('_', ' ')).join(', ');

  return (
    <>
      <button
        type="button"
        onClick={() => setSheetOpen(true)}
        className="w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-center gap-3 hover:border-blue-400 transition-colors"
      >
        <UserAvatar user={currentUser} size="md" />
        <div className="min-w-0 flex-1">
          <div className="text-sm font-bold text-slate-900 dark:text-slate-100 truncate">
            {currentUser.displayName}
          </div>
          <div className="text-xs text-slate-500 dark:text-slate-400 truncate">
            {ACADEMIC_RANK_LABELS[currentUser.academicRank]} · {adminText} · Simulated
          </div>
        </div>
        <span className="inline-flex items-center gap-1 px-2.5 py-1.5 rounded-xl border border-slate-300 dark:border-slate-700 text-xs font-semibold text-slate-700 dark:text-slate-200 shrink-0">
          <ArrowLeftRight className="w-3.5 h-3.5" /> Role
        </span>
      </button>

      {sheetOpen && (
        <div className="fixed inset-0 z-50 bg-slate-950/50 flex items-end sm:items-center justify-center">
          <div className="w-full max-w-md max-h-[88vh] overflow-y-auto rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-5 space-y-4">
            <div className="flex items-start justify-between gap-2">
              <div>
                <h3 className="text-base font-bold">Switch Demo Role & User</h3>
                <p className="mt-0.5 text-xs text-slate-500 flex items-start gap-1">
                  <ShieldAlert className="w-3.5 h-3.5 text-amber-600 shrink-0 mt-0.5" />
                  <span>
                    Simulated client-side role preview only. Real permissions must be enforced by
                    the server.
                  </span>
                </p>
              </div>
              <button
                type="button"
                onClick={() => setSheetOpen(false)}
                className="p-1.5 rounded-lg hover:bg-slate-100 dark:hover:bg-slate-800"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="space-y-1.5">
              <div className="text-xs font-semibold text-slate-500">Demo Team Member</div>
              {users.map((u) => {
                const selected = u.id === currentUser.id;
                return (
                  <button
                    key={u.id}
                    type="button"
                    onClick={() => switchDemoUser(u.id)}
                    className={`w-full text-left p-2.5 rounded-xl border flex items-center gap-3 ${
                      selected
                        ? 'border-blue-600 bg-blue-50/70 dark:bg-blue-950/30'
                        : 'border-slate-200 dark:border-slate-800'
                    }`}
                  >
                    <UserAvatar user={u} size="sm" />
                    <div className="min-w-0 flex-1">
                      <div className="text-xs font-semibold truncate">{u.displayName}</div>
                      <div className="text-[11px] text-slate-500 truncate">
                        {ACADEMIC_RANK_LABELS[u.academicRank]}
                      </div>
                    </div>
                    {selected && <CheckCircle2 className="w-4 h-4 text-blue-600 shrink-0" />}
                  </button>
                );
              })}
            </div>

            <div className="space-y-1.5">
              <label className="block text-xs font-semibold text-slate-500">
                Simulated Academic Rank
              </label>
              <select
                value={currentUser.academicRank}
                onChange={(e) => setSimulatedRank(e.target.value as AcademicRank)}
                className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
              >
                {(Object.keys(ACADEMIC_RANK_LABELS) as AcademicRank[]).map((r) => (
                  <option key={r} value={r}>
                    {ACADEMIC_RANK_LABELS[r]}
                  </option>
                ))}
              </select>
            </div>

            <div className="space-y-1.5">
              <div className="text-xs font-semibold text-slate-500">
                Simulated Admin Roles (separate from rank)
              </div>
              <div className="flex flex-wrap gap-2">
                {([AdminRole.Owner, AdminRole.Developer, AdminRole.CategoryAdmin] as const).map(
                  (role) => {
                    const active = currentUser.adminRoles.includes(role);
                    return (
                      <button
                        key={role}
                        type="button"
                        onClick={() => toggleSimulatedAdminRole(role)}
                        className={`px-3 py-1.5 rounded-xl text-xs font-medium border ${
                          active
                            ? 'bg-indigo-600 text-white border-indigo-600'
                            : 'border-slate-300 dark:border-slate-700 text-slate-700 dark:text-slate-300'
                        }`}
                      >
                        {role.replace('_', ' ')}
                      </button>
                    );
                  },
                )}
              </div>
            </div>

            <button
              type="button"
              onClick={() => setSheetOpen(false)}
              className="w-full py-2.5 rounded-xl text-xs font-semibold bg-blue-600 text-white"
            >
              Done
            </button>
          </div>
        </div>
      )}
    </>
  );
};

export const HomeView: React.FC = () => {
  const {
    currentUser,
    visibleTasks,
    visibleProjects,
    visibleLists,
    users,
    usersById,
    comments,
    navigate,
  } = useAppState();

  const todaysTasks = visibleTasks.filter(
    (t) => t.dueDate === DEMO_TODAY && t.status !== 'done',
  );
  const overdueTasks = visibleTasks.filter(
    (t) => t.dueDate < DEMO_TODAY && t.status !== 'done',
  );
  const reviewsAwaiting = visibleTasks.filter(
    (t) =>
      t.reviewDecision === 'pending' &&
      (t.reviewerIds.includes(currentUser.id) || t.status === 'in_review'),
  );
  const upcoming = visibleTasks
    .filter((t) => t.dueDate > DEMO_TODAY && t.status !== 'done')
    .slice(0, 4);

  return (
    <div className="space-y-5 pb-16">
      <RoleBanner />

      <div className="grid grid-cols-2 gap-2.5">
        {[
          {
            label: 'Due Today',
            value: todaysTasks.length,
            tone: 'text-blue-700 dark:text-blue-400',
            route: 'my-tasks' as const,
          },
          {
            label: 'Overdue',
            value: overdueTasks.length,
            tone:
              overdueTasks.length > 0
                ? 'text-red-600 dark:text-red-400'
                : 'text-emerald-600 dark:text-emerald-400',
            route: 'my-tasks' as const,
          },
          {
            label: 'Reviews',
            value: reviewsAwaiting.length,
            tone: 'text-amber-600 dark:text-amber-400',
            route: 'my-tasks' as const,
          },
          {
            label: 'Projects',
            value: visibleProjects.length,
            tone: 'text-teal-700 dark:text-teal-400',
            route: 'projects' as const,
          },
        ].map((kpi) => (
          <button
            key={kpi.label}
            type="button"
            onClick={() => navigate(kpi.route)}
            className="text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400 transition-colors"
          >
            <div className={`text-2xl font-extrabold tabular-nums ${kpi.tone}`}>
              {kpi.value}
            </div>
            <div className="mt-0.5 text-xs font-semibold text-slate-600 dark:text-slate-400">
              {kpi.label}
            </div>
          </button>
        ))}
      </div>

      {isSeniorAcademicRank(currentUser.academicRank) && (
        <div className="p-4 rounded-2xl border border-blue-200 dark:border-blue-900/60 bg-blue-50/70 dark:bg-blue-950/30 space-y-2.5">
          <div>
            <h3 className="text-sm font-bold text-slate-900 dark:text-slate-100">
              Group Overview
            </h3>
            <p className="text-[11px] text-slate-600 dark:text-slate-400">
              Senior demo rank summary · Restricted & personal items remain hidden.
            </p>
          </div>
          <p className="text-xs text-slate-800 dark:text-slate-200">
            {users.length} active members ·{' '}
            {visibleTasks.filter((t) => t.status === 'done').length} of{' '}
            {visibleTasks.length} visible tasks done · {visibleLists.length} accessible lists
          </p>
          <div className="flex flex-wrap gap-2">
            <button
              type="button"
              onClick={() => navigate('reports')}
              className="px-3 py-1.5 text-xs font-semibold rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
            >
              Group Reports
            </button>
            <button
              type="button"
              onClick={() => navigate('team')}
              className="px-3 py-1.5 text-xs font-semibold rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
            >
              Team Hierarchy
            </button>
          </div>
        </div>
      )}

      <section className="space-y-2.5">
        <SectionHeader
          title="Today's Tasks"
          subtitle={DEMO_TODAY}
          action={
            <button
              type="button"
              onClick={() => navigate('my-tasks')}
              className="text-xs font-semibold text-blue-600"
            >
              View all
            </button>
          }
        />
        {todaysTasks.length === 0 ? (
          <EmptyState
            title="Nothing due today"
            description="No visible tasks have a deadline set for today."
          />
        ) : (
          <div className="space-y-2.5">
            {todaysTasks.map((task) => (
              <TaskCardRow key={task.id} task={task} />
            ))}
          </div>
        )}
      </section>

      <section className="space-y-2.5">
        <SectionHeader title="Overdue Tasks" />
        {overdueTasks.length === 0 ? (
          <EmptyState
            title="All caught up"
            description="No overdue tasks in your visible workspace."
          />
        ) : (
          <div className="space-y-2.5">
            {overdueTasks.map((task) => (
              <TaskCardRow key={task.id} task={task} />
            ))}
          </div>
        )}
      </section>

      <section className="space-y-2.5">
        <SectionHeader title="Reviews Awaiting Action" />
        {reviewsAwaiting.length === 0 ? (
          <p className="text-xs text-slate-500">
            No reviews awaiting action for this demo role.
          </p>
        ) : (
          <div className="space-y-2.5">
            {reviewsAwaiting.map((task) => (
              <TaskCardRow key={task.id} task={task} />
            ))}
          </div>
        )}
      </section>

      <section className="space-y-2.5">
        <SectionHeader title="Upcoming Deadlines" />
        <div className="space-y-2.5">
          {upcoming.map((task) => (
            <TaskCardRow key={task.id} task={task} />
          ))}
        </div>
      </section>

      <section className="space-y-2.5">
        <SectionHeader
          title="Project Summaries"
          action={
            <button
              type="button"
              onClick={() => navigate('projects')}
              className="text-xs font-semibold text-blue-600"
            >
              All projects
            </button>
          }
        />
        <div className="space-y-2.5">
          {visibleProjects.map((p) => (
            <button
              key={p.id}
              type="button"
              onClick={() => navigate('project-detail', { projectId: p.id })}
              className="w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2"
            >
              <div className="flex items-center justify-between gap-2">
                <span className="text-sm font-bold truncate">{p.name}</span>
                <span className="text-xs font-extrabold text-blue-600">{p.progress}%</span>
              </div>
              <div className="h-1.5 rounded-full bg-slate-100 dark:bg-slate-800 overflow-hidden">
                <div className="h-full bg-blue-600" style={{ width: `${p.progress}%` }} />
              </div>
              <p className="text-xs text-slate-500">
                {p.visibilityLabel} · Due {p.dueDate}
              </p>
            </button>
          ))}
        </div>
      </section>

      <section className="space-y-2.5">
        <SectionHeader title="Recent Activity" />
        <div className="rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-200 dark:divide-slate-800">
          {comments.slice(0, 4).map((c) => {
            const author = usersById[c.authorId];
            return (
              <button
                key={c.id}
                type="button"
                onClick={() => navigate('task-detail', { taskId: c.taskId })}
                className="w-full text-left px-3.5 py-3 flex items-start gap-2.5 hover:bg-slate-50 dark:hover:bg-slate-800/40"
              >
                <UserAvatar user={author} size="sm" />
                <div className="min-w-0 flex-1">
                  <p className="text-xs text-slate-800 dark:text-slate-200 line-clamp-2">
                    {c.text}
                  </p>
                  <p className="mt-0.5 text-[11px] text-slate-500">
                    {author?.displayName ?? c.authorId} · {c.createdAt}
                  </p>
                </div>
              </button>
            );
          })}
        </div>
      </section>
    </div>
  );
};

export const MyTasksView: React.FC = () => {
  const { currentUser, visibleTasks } = useAppState();
  const [scope, setScope] = useState<
    'assigned_to' | 'assigned_by' | 'collab' | 'review' | 'watched'
  >('assigned_to');
  const [statusFilter, setStatusFilter] = useState<'all' | TaskStatus>('all');
  const [priorityFilter, setPriorityFilter] = useState<'all' | TaskPriority>('all');
  const [deadlineFilter, setDeadlineFilter] = useState<
    'all' | 'overdue' | 'today' | 'upcoming'
  >('all');

  const scoped = useMemo(() => {
    return visibleTasks
      .filter((t) => {
        if (scope === 'assigned_to' && !t.assigneeIds.includes(currentUser.id)) return false;
        if (scope === 'assigned_by' && t.ownerId !== currentUser.id) return false;
        if (scope === 'collab' && !t.collaboratorIds.includes(currentUser.id)) return false;
        if (scope === 'review' && !t.reviewerIds.includes(currentUser.id)) return false;
        if (scope === 'watched' && !t.watcherIds.includes(currentUser.id)) return false;
        if (statusFilter !== 'all' && t.status !== statusFilter) return false;
        if (priorityFilter !== 'all' && t.priority !== priorityFilter) return false;
        if (deadlineFilter === 'overdue' && !(t.dueDate < DEMO_TODAY && t.status !== 'done')) {
          return false;
        }
        if (deadlineFilter === 'today' && t.dueDate !== DEMO_TODAY) return false;
        if (deadlineFilter === 'upcoming' && t.dueDate <= DEMO_TODAY) return false;
        return true;
      })
      .sort((a, b) => a.dueDate.localeCompare(b.dueDate));
  }, [visibleTasks, scope, currentUser.id, statusFilter, priorityFilter, deadlineFilter]);

  return (
    <div className="space-y-3.5 pb-16">
      <div className="flex gap-1.5 overflow-x-auto pb-1">
        {(
          [
            ['assigned_to', 'Assigned'],
            ['assigned_by', 'Created'],
            ['collab', 'Collaborating'],
            ['review', 'Reviews'],
            ['watched', 'Watched'],
          ] as const
        ).map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setScope(id)}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold whitespace-nowrap border ${
              scope === id
                ? 'bg-blue-600 text-white border-blue-600'
                : 'bg-white dark:bg-slate-900 border-slate-200 dark:border-slate-800 text-slate-700 dark:text-slate-300'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      <div className="flex gap-2 overflow-x-auto pb-1">
        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value as 'all' | TaskStatus)}
          className="px-2.5 py-1.5 rounded-xl text-xs font-medium border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
        >
          <option value="all">All statuses</option>
          {(Object.keys(TASK_STATUS_LABELS) as TaskStatus[]).map((s) => (
            <option key={s} value={s}>
              {TASK_STATUS_LABELS[s]}
            </option>
          ))}
        </select>

        <select
          value={priorityFilter}
          onChange={(e) => setPriorityFilter(e.target.value as 'all' | TaskPriority)}
          className="px-2.5 py-1.5 rounded-xl text-xs font-medium border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
        >
          <option value="all">All priorities</option>
          {(Object.keys(TASK_PRIORITY_LABELS) as TaskPriority[]).map((p) => (
            <option key={p} value={p}>
              {TASK_PRIORITY_LABELS[p]}
            </option>
          ))}
        </select>

        <select
          value={deadlineFilter}
          onChange={(e) =>
            setDeadlineFilter(e.target.value as 'all' | 'overdue' | 'today' | 'upcoming')
          }
          className="px-2.5 py-1.5 rounded-xl text-xs font-medium border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
        >
          <option value="all">All deadlines</option>
          <option value="overdue">Overdue</option>
          <option value="today">Due today</option>
          <option value="upcoming">Upcoming</option>
        </select>
      </div>

      {scoped.length === 0 ? (
        <EmptyState
          title="No matching tasks"
          description="Try resetting filters or switching to another demo role."
          action={
            <button
              type="button"
              onClick={() => {
                setStatusFilter('all');
                setPriorityFilter('all');
                setDeadlineFilter('all');
              }}
              className="px-3 py-1.5 rounded-xl text-xs font-semibold border border-slate-300 dark:border-slate-700"
            >
              Reset Filters
            </button>
          }
        />
      ) : (
        <div className="space-y-2.5">
          {scoped.map((task) => (
            <TaskCardRow key={task.id} task={task} />
          ))}
        </div>
      )}
    </div>
  );
};

export const TaskDetailView: React.FC = () => {
  const {
    routeParams,
    tasksById,
    visibleTasks,
    listsById,
    projectsById,
    categoriesById,
    usersById,
    users,
    comments,
    updateTask,
    toggleSubtask,
    addComment,
    recordReviewDecision,
    navigate,
    showToast,
  } = useAppState();
  const [commentText, setCommentText] = useState('');
  const [reviewNote, setReviewNote] = useState('');
  const [editOpen, setEditOpen] = useState(false);

  const task = (routeParams.taskId && tasksById[routeParams.taskId]) || visibleTasks[0];

  const [editTitle, setEditTitle] = useState('');
  const [editDesc, setEditDesc] = useState('');
  const [editPriority, setEditPriority] = useState<TaskPriority>('medium');
  const [editDueDate, setEditDueDate] = useState('2026-12-16');
  const [editDueTime, setEditDueTime] = useState('17:00');
  const [editRestricted, setEditRestricted] = useState(false);
  const [editAssignees, setEditAssignees] = useState<string[]>([]);

  if (!task || !visibleTasks.some((t) => t.id === task.id)) {
    return (
      <EmptyState
        title="Task not accessible"
        description="This restricted or private task is hidden for the active simulated role."
      />
    );
  }

  const taskComments = comments.filter((c) => c.taskId === task.id);
  const category = categoriesById[task.categoryId];
  const list = listsById[task.listId];
  const project = task.projectId ? projectsById[task.projectId] : undefined;

  const openEditor = () => {
    setEditTitle(task.title);
    setEditDesc(task.description);
    setEditPriority(task.priority);
    setEditDueDate(task.dueDate);
    setEditDueTime(task.dueTime);
    setEditRestricted(task.restricted);
    setEditAssignees(task.assigneeIds);
    setEditOpen(true);
  };

  const userNames = (ids: string[]) =>
    ids.length === 0 ? 'None' : ids.map((id) => usersById[id]?.displayName ?? id).join(', ');

  return (
    <div className="space-y-4 pb-8">
      <div className="flex items-center justify-between gap-2">
        <button
          type="button"
          onClick={() => navigate('my-tasks')}
          className="inline-flex items-center gap-1 text-xs font-semibold text-blue-600"
        >
          <ArrowLeft className="w-3.5 h-3.5" /> Back
        </button>
        <div className="flex items-center gap-2">
          {task.restricted && <RestrictedIndicator />}
          <button
            type="button"
            onClick={openEditor}
            className="inline-flex items-center gap-1 px-2.5 py-1 rounded-xl border border-slate-300 dark:border-slate-700 text-xs font-semibold"
          >
            <Edit3 className="w-3.5 h-3.5" /> Edit
          </button>
        </div>
      </div>

      {task.restricted && (
        <div className="p-3.5 rounded-2xl border border-amber-300 dark:border-amber-800 bg-amber-50/70 dark:bg-amber-950/30 text-xs flex items-start gap-2">
          <Lock className="w-4 h-4 text-amber-700 dark:text-amber-300 shrink-0 mt-0.5" />
          <span>
            Restricted Task: Limited to owner, assignees, collaborators, reviewers, and watchers.
          </span>
        </div>
      )}

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <h2 className="text-lg font-bold leading-snug">{task.title}</h2>
        <div className="flex flex-wrap items-center gap-2">
          <StatusLabel status={task.status} />
          <PriorityLabel priority={task.priority} />
          {category && (
            <span className="px-2 py-0.5 rounded-md text-[11px] bg-slate-100 dark:bg-slate-800 font-medium">
              {category.name}
            </span>
          )}
        </div>
        <p className="text-sm text-slate-600 dark:text-slate-300">{task.description}</p>

        <div className="flex flex-wrap gap-2 pt-1">
          {list && (
            <button
              type="button"
              onClick={() => navigate('list-detail', { listId: list.id })}
              className="px-2.5 py-1 rounded-lg text-xs border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-800/50"
            >
              List: {list.name}
            </button>
          )}
          {project && (
            <button
              type="button"
              onClick={() => navigate('project-detail', { projectId: project.id })}
              className="px-2.5 py-1 rounded-lg text-xs border border-slate-200 dark:border-slate-800 bg-slate-50 dark:bg-slate-800/50"
            >
              Project: {project.name}
            </button>
          )}
        </div>

        <div className="pt-2 border-t border-slate-200 dark:border-slate-800 space-y-2">
          <div className="flex justify-between text-xs text-slate-500">
            <span>
              Start {task.startDate} · Due {task.dueDate} {task.dueTime}
            </span>
            <span className="font-bold text-blue-600">{task.progress}%</span>
          </div>
          <input
            type="range"
            min={0}
            max={100}
            step={5}
            value={task.progress}
            onChange={(e) => updateTask(task.id, { progress: Number(e.target.value) })}
            className="w-full accent-blue-600"
          />
          <div className="flex flex-wrap gap-1.5">
            {(Object.keys(TASK_STATUS_LABELS) as TaskStatus[]).map((s) => (
              <button
                key={s}
                type="button"
                onClick={() => updateTask(task.id, { status: s })}
                className={`px-2.5 py-1 rounded-lg text-xs font-medium border ${
                  task.status === s
                    ? 'bg-blue-600 text-white border-blue-600'
                    : 'border-slate-200 dark:border-slate-700'
                }`}
              >
                {TASK_STATUS_LABELS[s]}
              </button>
            ))}
          </div>
        </div>
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-1.5 text-xs">
        <div className="text-sm font-bold mb-1">People & Roles</div>
        <div>
          <strong>Owner:</strong> {usersById[task.ownerId]?.displayName ?? task.ownerId}
        </div>
        <div>
          <strong>Assignees:</strong> {userNames(task.assigneeIds)}
        </div>
        <div>
          <strong>Collaborators:</strong> {userNames(task.collaboratorIds)}
        </div>
        <div>
          <strong>Reviewers:</strong> {userNames(task.reviewerIds)}
        </div>
        <div>
          <strong>Watchers:</strong> {userNames(task.watcherIds)}
        </div>
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="text-sm font-bold">
          Subtasks ({task.subtasks.filter((s) => s.completed).length}/{task.subtasks.length})
        </div>
        {task.subtasks.length === 0 ? (
          <p className="text-xs text-slate-500">No subtasks on this demo task.</p>
        ) : (
          <div className="space-y-2">
            {task.subtasks.map((s) => (
              <label key={s.id} className="flex items-center gap-2.5 text-sm cursor-pointer">
                <input
                  type="checkbox"
                  checked={s.completed}
                  onChange={() => toggleSubtask(task.id, s.id)}
                />
                <span className={s.completed ? 'line-through text-slate-400' : ''}>
                  {s.title}
                </span>
              </label>
            ))}
          </div>
        )}

        {task.dependencyIds.length > 0 && (
          <div className="pt-2 border-t border-slate-200 dark:border-slate-800 space-y-1.5">
            <div className="text-xs font-bold flex items-center gap-1">
              <Link2 className="w-3.5 h-3.5" /> Dependencies
            </div>
            <div className="flex flex-wrap gap-1.5">
              {task.dependencyIds.map((depId) => (
                <button
                  key={depId}
                  type="button"
                  onClick={() => navigate('task-detail', { taskId: depId })}
                  className="px-2.5 py-1 rounded-lg text-xs border border-slate-200 dark:border-slate-700"
                >
                  {tasksById[depId]?.title ?? depId}
                </button>
              ))}
            </div>
          </div>
        )}
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="flex items-center justify-between">
          <div className="text-sm font-bold">Review Decision</div>
          <span className="text-xs font-semibold text-blue-600">
            {REVIEW_DECISION_LABELS[task.reviewDecision]}
          </span>
        </div>
        <input
          type="text"
          value={reviewNote}
          onChange={(e) => setReviewNote(e.target.value)}
          placeholder="Optional review note (local demo)..."
          className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
        />
        <div className="flex flex-wrap gap-2">
          {(['approved', 'changes_requested', 'rejected'] as ReviewDecision[]).map((d) => (
            <button
              key={d}
              type="button"
              onClick={() => {
                recordReviewDecision(task.id, d, reviewNote);
                setReviewNote('');
              }}
              className="px-3 py-1.5 rounded-xl text-xs font-semibold border border-slate-300 dark:border-slate-700 hover:bg-slate-100 dark:hover:bg-slate-800"
            >
              {REVIEW_DECISION_LABELS[d]}
            </button>
          ))}
        </div>
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2.5">
        <div className="text-sm font-bold flex items-center gap-1.5">
          <Paperclip className="w-4 h-4" /> Attachments (Demo-Only Rows)
        </div>
        {task.attachments.length === 0 ? (
          <p className="text-xs text-slate-500">No demo attachments on this task.</p>
        ) : (
          task.attachments.map((att) => (
            <div
              key={att.id}
              className="flex items-center justify-between gap-2 text-xs p-2.5 rounded-xl bg-slate-50 dark:bg-slate-800/50"
            >
              <div className="min-w-0">
                <div className="font-semibold truncate">{att.fileName}</div>
                <div className="text-[11px] text-slate-500">
                  {att.fileSizeLabel} · {att.uploadedAt}
                </div>
              </div>
              <button
                type="button"
                onClick={() =>
                  showToast('Not connected in this frontend demo — requires backend API.')
                }
                className="px-2.5 py-1 rounded-lg border border-slate-300 dark:border-slate-700 shrink-0"
              >
                Demo Row
              </button>
            </div>
          ))
        )}
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="text-sm font-bold flex items-center gap-1.5">
          <MessageSquare className="w-4 h-4" /> Comments & Activity ({taskComments.length})
        </div>
        <div className="space-y-2">
          {taskComments.map((c) => (
            <div key={c.id} className="p-2.5 rounded-xl bg-slate-50 dark:bg-slate-800/50 text-xs">
              <div className="font-semibold">
                {usersById[c.authorId]?.displayName ?? c.authorId}{' '}
                <span className="font-normal text-slate-500">· {c.createdAt}</span>
              </div>
              <p className="mt-0.5 text-slate-700 dark:text-slate-300">{c.text}</p>
            </div>
          ))}
        </div>
        <div className="flex gap-2">
          <input
            type="text"
            value={commentText}
            onChange={(e) => setCommentText(e.target.value)}
            placeholder="Add local demo comment..."
            className="flex-1 px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
          />
          <button
            type="button"
            onClick={() => {
              addComment(task.id, commentText);
              setCommentText('');
            }}
            className="px-3.5 py-2 rounded-xl text-xs font-semibold bg-blue-600 text-white"
          >
            Post
          </button>
        </div>
      </div>

      {editOpen && (
        <div className="fixed inset-0 z-50 bg-slate-950/50 flex items-end sm:items-center justify-center">
          <div className="w-full max-w-md max-h-[90vh] overflow-y-auto rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-5 space-y-3">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-bold">Edit Demo Task</h3>
              <button type="button" onClick={() => setEditOpen(false)}>
                <X className="w-4 h-4" />
              </button>
            </div>
            <input
              type="text"
              value={editTitle}
              onChange={(e) => setEditTitle(e.target.value)}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <textarea
              value={editDesc}
              onChange={(e) => setEditDesc(e.target.value)}
              rows={3}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <div className="grid grid-cols-2 gap-2">
              <select
                value={editPriority}
                onChange={(e) => setEditPriority(e.target.value as TaskPriority)}
                className="px-2.5 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
              >
                {(Object.keys(TASK_PRIORITY_LABELS) as TaskPriority[]).map((p) => (
                  <option key={p} value={p}>
                    {TASK_PRIORITY_LABELS[p]}
                  </option>
                ))}
              </select>
              <input
                type="date"
                value={editDueDate}
                onChange={(e) => setEditDueDate(e.target.value)}
                className="px-2.5 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
              />
            </div>
            <input
              type="text"
              value={editDueTime}
              onChange={(e) => setEditDueTime(e.target.value)}
              placeholder="Due time (e.g. 17:00)"
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <label className="flex items-center gap-2 text-xs">
              <input
                type="checkbox"
                checked={editRestricted}
                onChange={(e) => setEditRestricted(e.target.checked)}
              />
              Restricted Task (direct participants only)
            </label>
            <div className="space-y-1">
              <div className="text-xs font-semibold">Assignees</div>
              <div className="flex flex-wrap gap-1.5">
                {users.map((u) => {
                  const selected = editAssignees.includes(u.id);
                  return (
                    <button
                      key={u.id}
                      type="button"
                      onClick={() =>
                        setEditAssignees((prev) =>
                          selected ? prev.filter((id) => id !== u.id) : [...prev, u.id],
                        )
                      }
                      className={`px-2.5 py-1 rounded-lg text-xs border ${
                        selected
                          ? 'bg-blue-600 text-white border-blue-600'
                          : 'border-slate-300 dark:border-slate-700'
                      }`}
                    >
                      {u.displayName}
                    </button>
                  );
                })}
              </div>
            </div>
            <button
              type="button"
              onClick={() => {
                if (!editTitle.trim()) return;
                updateTask(task.id, {
                  title: editTitle.trim(),
                  description: editDesc.trim(),
                  priority: editPriority,
                  dueDate: editDueDate,
                  dueTime: editDueTime,
                  restricted: editRestricted,
                  assigneeIds: editAssignees,
                });
                setEditOpen(false);
                showToast('Task updated locally');
              }}
              className="w-full py-2.5 rounded-xl text-xs font-semibold bg-blue-600 text-white"
            >
              Update Demo Task
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

export const ListsView: React.FC = () => {
  const {
    visibleLists,
    visibleTasks,
    categories,
    categoriesById,
    templates,
    users,
    currentUser,
    createList,
    createListFromTemplate,
    navigate,
  } = useAppState();
  const [tab, setTab] = useState<'all' | 'personal' | 'work' | 'templates'>('all');
  const [createOpen, setCreateOpen] = useState(false);
  const [name, setName] = useState('');
  const [desc, setDesc] = useState('');
  const [listType, setListType] = useState<'personal' | 'work'>('work');
  const [categoryId, setCategoryId] = useState(categories[0]?.id ?? 'cat-field');
  const [seniorVisibility, setSeniorVisibility] = useState(true);
  const [sharedUserIds, setSharedUserIds] = useState<string[]>([]);

  const filtered = visibleLists.filter((l) => {
    if (tab === 'personal') return l.type === 'personal';
    if (tab === 'work') return l.type === 'work';
    return true;
  });

  return (
    <div className="space-y-4 pb-16">
      <div className="flex items-center justify-between gap-2">
        <div className="flex gap-1.5 overflow-x-auto pb-1">
          {(
            [
              ['all', 'All Visible'],
              ['personal', 'Personal'],
              ['work', 'Work'],
              ['templates', 'Templates'],
            ] as const
          ).map(([id, label]) => (
            <button
              key={id}
              type="button"
              onClick={() => setTab(id)}
              className={`px-3 py-1.5 rounded-xl text-xs font-semibold whitespace-nowrap border ${
                tab === id
                  ? 'bg-blue-600 text-white border-blue-600'
                  : 'bg-white dark:bg-slate-900 border-slate-200 dark:border-slate-800'
              }`}
            >
              {label}
            </button>
          ))}
        </div>
        <button
          type="button"
          onClick={() => setCreateOpen(true)}
          className="px-3 py-1.5 rounded-xl text-xs font-semibold bg-blue-600 text-white shrink-0"
        >
          + List
        </button>
      </div>

      {tab === 'templates' ? (
        <div className="space-y-3">
          <SectionHeader
            title="List Templates"
            subtitle="Seed a new local demo list in one tap"
          />
          {templates.map((tpl) => (
            <div
              key={tpl.id}
              className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex items-center justify-between gap-3"
            >
              <div className="min-w-0">
                <div className="text-sm font-bold">{tpl.name}</div>
                <p className="text-xs text-slate-500 mt-0.5">{tpl.description}</p>
                <p className="text-[11px] text-slate-400 mt-1">
                  {tpl.defaultType} list · {tpl.sampleTaskTitles.length} starter tasks
                </p>
              </div>
              <button
                type="button"
                onClick={() => {
                  const created = createListFromTemplate(tpl.id);
                  navigate('list-detail', { listId: created.id });
                }}
                className="px-3 py-1.5 rounded-xl text-xs font-semibold bg-blue-600 text-white shrink-0"
              >
                Use
              </button>
            </div>
          ))}
        </div>
      ) : filtered.length === 0 ? (
        <EmptyState
          title="No lists in this view"
          description="Personal lists belonging to other members remain private unless explicitly shared."
        />
      ) : (
        <div className="space-y-2.5">
          {filtered.map((list) => {
            const count = visibleTasks.filter((t) => t.listId === list.id).length;
            return (
              <button
                key={list.id}
                type="button"
                onClick={() => navigate('list-detail', { listId: list.id })}
                className="w-full text-left p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400"
              >
                <div className="flex items-center justify-between gap-2">
                  <span className="font-bold text-sm flex items-center gap-2 truncate">
                    {list.type === 'personal' ? (
                      <Lock className="w-4 h-4 text-amber-600 shrink-0" />
                    ) : (
                      <ListTodo className="w-4 h-4 text-blue-600 shrink-0" />
                    )}
                    <span className="truncate">{list.name}</span>
                  </span>
                  <span className="text-xs font-bold text-blue-600 shrink-0">{count}</span>
                </div>
                <p className="mt-1 text-xs text-slate-600 dark:text-slate-400 line-clamp-2">
                  {list.description}
                </p>
                <p className="mt-2 text-[11px] text-slate-500 truncate">
                  {list.visibilityLabel} · {categoriesById[list.categoryId]?.name ?? list.categoryId}
                </p>
              </button>
            );
          })}
        </div>
      )}

      {createOpen && (
        <div className="fixed inset-0 z-50 bg-slate-950/50 flex items-end sm:items-center justify-center">
          <div className="w-full max-w-md max-h-[90vh] overflow-y-auto rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-5 space-y-3">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-bold">New Demo List</h3>
              <button type="button" onClick={() => setCreateOpen(false)}>
                <X className="w-4 h-4" />
              </button>
            </div>
            <input
              type="text"
              value={name}
              onChange={(e) => setName(e.target.value)}
              placeholder="List name"
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <textarea
              value={desc}
              onChange={(e) => setDesc(e.target.value)}
              placeholder="Description"
              rows={2}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <div className="grid grid-cols-2 gap-2">
              <button
                type="button"
                onClick={() => setListType('personal')}
                className={`py-2 rounded-xl text-xs font-semibold border ${
                  listType === 'personal'
                    ? 'bg-blue-600 text-white border-blue-600'
                    : 'border-slate-300 dark:border-slate-700'
                }`}
              >
                Personal (Private)
              </button>
              <button
                type="button"
                onClick={() => setListType('work')}
                className={`py-2 rounded-xl text-xs font-semibold border ${
                  listType === 'work'
                    ? 'bg-blue-600 text-white border-blue-600'
                    : 'border-slate-300 dark:border-slate-700'
                }`}
              >
                Work List
              </button>
            </div>
            <select
              value={categoryId}
              onChange={(e) => setCategoryId(e.target.value)}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
            >
              {categories.map((c) => (
                <option key={c.id} value={c.id}>
                  {c.name}
                </option>
              ))}
            </select>
            {listType === 'work' && (
              <label className="flex items-center gap-2 text-xs">
                <input
                  type="checkbox"
                  checked={seniorVisibility}
                  onChange={(e) => setSeniorVisibility(e.target.checked)}
                />
                Visible to senior academic ranks & supervisors
              </label>
            )}
            <div className="space-y-1">
              <div className="text-xs font-semibold">Explicitly share with (Demo)</div>
              <div className="flex flex-wrap gap-1.5">
                {users
                  .filter((u) => u.id !== currentUser.id)
                  .map((u) => {
                    const selected = sharedUserIds.includes(u.id);
                    return (
                      <button
                        key={u.id}
                        type="button"
                        onClick={() =>
                          setSharedUserIds((prev) =>
                            selected ? prev.filter((id) => id !== u.id) : [...prev, u.id],
                          )
                        }
                        className={`px-2.5 py-1 rounded-lg text-xs border ${
                          selected
                            ? 'bg-blue-600 text-white border-blue-600'
                            : 'border-slate-300 dark:border-slate-700'
                        }`}
                      >
                        {u.displayName}
                      </button>
                    );
                  })}
              </div>
            </div>
            <button
              type="button"
              onClick={() => {
                if (!name.trim()) return;
                createList({
                  name,
                  description: desc || 'Created in local demo workspace.',
                  type: listType,
                  categoryId,
                  sharedWithUserIds: sharedUserIds,
                  seniorVisibilityEnabled: listType === 'work' ? seniorVisibility : false,
                });
                setName('');
                setDesc('');
                setSharedUserIds([]);
                setCreateOpen(false);
              }}
              className="w-full py-2.5 rounded-xl text-xs font-semibold bg-blue-600 text-white"
            >
              Create Demo List
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

export const ListDetailView: React.FC = () => {
  const {
    routeParams,
    listsById,
    visibleLists,
    visibleTasks,
    usersById,
    users,
    categoriesById,
    updateList,
    navigate,
  } = useAppState();
  const [editList, setEditList] = useState<WorkList | null>(null);
  const [editName, setEditName] = useState('');
  const [editDesc, setEditDesc] = useState('');
  const [editSenior, setEditSenior] = useState(true);
  const [editShared, setEditShared] = useState<string[]>([]);

  const list = (routeParams.listId && listsById[routeParams.listId]) || visibleLists[0];
  if (!list || !visibleLists.some((l) => l.id === list.id)) {
    return (
      <EmptyState
        title="List not visible"
        description="Personal or restricted lists are hidden for the active simulated user."
      />
    );
  }

  const tasks = visibleTasks.filter((t) => t.listId === list.id);

  return (
    <div className="space-y-4 pb-16">
      <div className="flex items-center justify-between">
        <button
          type="button"
          onClick={() => navigate('lists')}
          className="inline-flex items-center gap-1 text-xs font-semibold text-blue-600"
        >
          <ArrowLeft className="w-3.5 h-3.5" /> Lists
        </button>
        <button
          type="button"
          onClick={() => {
            setEditList(list);
            setEditName(list.name);
            setEditDesc(list.description);
            setEditSenior(list.seniorVisibilityEnabled);
            setEditShared(list.sharedWithUserIds);
          }}
          className="inline-flex items-center gap-1 px-2.5 py-1 rounded-xl border border-slate-300 dark:border-slate-700 text-xs font-semibold"
        >
          <Edit3 className="w-3.5 h-3.5" /> Edit List
        </button>
      </div>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-2 text-xs">
        <h2 className="text-base font-bold text-slate-900 dark:text-slate-100">{list.name}</h2>
        <p className="text-slate-600 dark:text-slate-400">{list.description}</p>
        <div className="pt-2 border-t border-slate-200 dark:border-slate-800 space-y-1">
          <div>
            <strong>Demo Sharing:</strong> {list.visibilityLabel}
          </div>
          <div>
            <strong>Category:</strong> {categoriesById[list.categoryId]?.name ?? list.categoryId}
          </div>
          <div>
            <strong>Explicitly shared:</strong>{' '}
            {list.sharedWithUserIds.length === 0
              ? 'None'
              : list.sharedWithUserIds.map((id) => usersById[id]?.displayName ?? id).join(', ')}
          </div>
        </div>
      </div>

      <SectionHeader title={`Tasks in List (${tasks.length})`} />
      {tasks.length === 0 ? (
        <EmptyState title="No visible tasks" description="This list currently has no visible tasks." />
      ) : (
        <div className="space-y-2.5">
          {tasks.map((t) => (
            <TaskCardRow key={t.id} task={t} />
          ))}
        </div>
      )}

      {editList && (
        <div className="fixed inset-0 z-50 bg-slate-950/50 flex items-end sm:items-center justify-center">
          <div className="w-full max-w-md max-h-[88vh] overflow-y-auto rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-5 space-y-3">
            <div className="flex items-center justify-between">
              <h3 className="text-base font-bold">Edit List Settings</h3>
              <button type="button" onClick={() => setEditList(null)}>
                <X className="w-4 h-4" />
              </button>
            </div>
            <input
              type="text"
              value={editName}
              onChange={(e) => setEditName(e.target.value)}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            <textarea
              value={editDesc}
              onChange={(e) => setEditDesc(e.target.value)}
              rows={2}
              className="w-full px-3 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
            />
            {editList.type === 'work' && (
              <label className="flex items-center gap-2 text-xs">
                <input
                  type="checkbox"
                  checked={editSenior}
                  onChange={(e) => setEditSenior(e.target.checked)}
                />
                Visible to senior academic ranks & supervisors
              </label>
            )}
            <div className="space-y-1">
              <div className="text-xs font-semibold">Explicitly shared users</div>
              <div className="flex flex-wrap gap-1.5">
                {users
                  .filter((u) => u.id !== editList.ownerId)
                  .map((u) => {
                    const selected = editShared.includes(u.id);
                    return (
                      <button
                        key={u.id}
                        type="button"
                        onClick={() =>
                          setEditShared((prev) =>
                            selected ? prev.filter((id) => id !== u.id) : [...prev, u.id],
                          )
                        }
                        className={`px-2.5 py-1 rounded-lg text-xs border ${
                          selected
                            ? 'bg-blue-600 text-white border-blue-600'
                            : 'border-slate-300 dark:border-slate-700'
                        }`}
                      >
                        {u.displayName}
                      </button>
                    );
                  })}
              </div>
            </div>
            <button
              type="button"
              onClick={() => {
                if (!editName.trim()) return;
                updateList(editList.id, {
                  name: editName.trim(),
                  description: editDesc.trim(),
                  seniorVisibilityEnabled: editSenior,
                  sharedWithUserIds: editShared,
                });
                setEditList(null);
              }}
              className="w-full py-2.5 rounded-xl text-xs font-semibold bg-blue-600 text-white"
            >
              Save List Changes
            </button>
          </div>
        </div>
      )}
    </div>
  );
};

export const ProjectsView: React.FC = () => {
  const { visibleProjects, currentUser, navigate } = useAppState();
  const [filter, setFilter] = useState<'all' | 'mine' | 'group' | 'restricted'>('all');

  const filtered = visibleProjects.filter((p) => {
    if (filter === 'group') return p.visibleToWholeGroup;
    if (filter === 'restricted') return !p.visibleToWholeGroup;
    if (filter === 'mine') {
      return p.ownerId === currentUser.id || p.members.some((m) => m.userId === currentUser.id);
    }
    return true;
  });

  return (
    <div className="space-y-4 pb-16">
      <div className="flex gap-1.5 overflow-x-auto pb-1">
        {(
          [
            ['all', `All (${visibleProjects.length})`],
            ['mine', 'My memberships'],
            ['group', 'Whole group'],
            ['restricted', 'Member-only'],
          ] as const
        ).map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setFilter(id)}
            className={`px-3 py-1.5 rounded-xl text-xs font-semibold whitespace-nowrap border ${
              filter === id
                ? 'bg-blue-600 text-white border-blue-600'
                : 'bg-white dark:bg-slate-900 border-slate-200 dark:border-slate-800'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {filtered.length === 0 ? (
        <EmptyState
          title="No matching projects"
          description="Try another filter or switch simulated user on Home."
        />
      ) : (
        <div className="space-y-3">
          {filtered.map((p) => (
            <button
              key={p.id}
              type="button"
              onClick={() => navigate('project-detail', { projectId: p.id })}
              className="w-full text-left p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400 space-y-2.5"
            >
              <div className="flex items-center justify-between gap-2">
                <span className="font-bold text-sm flex items-center gap-2 truncate">
                  <FolderKanban className="w-4 h-4 text-blue-600 shrink-0" />
                  <span className="truncate">{p.name}</span>
                </span>
                <span className="text-xs font-extrabold text-blue-600 shrink-0">
                  {p.progress}%
                </span>
              </div>
              <p className="text-xs text-slate-600 dark:text-slate-400 line-clamp-2">
                {p.description}
              </p>
              <div className="h-1.5 rounded-full bg-slate-100 dark:bg-slate-800 overflow-hidden">
                <div className="h-full bg-blue-600" style={{ width: `${p.progress}%` }} />
              </div>
              <p className="text-[11px] text-slate-500">
                {p.visibilityLabel} · {p.startDate} to {p.dueDate} · {p.members.length} members
              </p>
            </button>
          ))}
        </div>
      )}
    </div>
  );
};

export const ProjectDetailView: React.FC = () => {
  const {
    routeParams,
    projectsById,
    visibleProjects,
    visibleLists,
    visibleTasks,
    usersById,
    navigate,
  } = useAppState();
  const project = (routeParams.projectId && projectsById[routeParams.projectId]) || visibleProjects[0];

  if (!project || !visibleProjects.some((p) => p.id === project.id)) {
    return (
      <EmptyState
        title="Project unavailable"
        description="Restricted projects require membership or Professor rank in this demo."
      />
    );
  }

  const projectLists = visibleLists.filter((l) => l.projectId === project.id);
  const projectTasks = visibleTasks.filter((t) => t.projectId === project.id);

  return (
    <div className="space-y-4 pb-8">
      <button
        type="button"
        onClick={() => navigate('projects')}
        className="inline-flex items-center gap-1 text-xs font-semibold text-blue-600"
      >
        <ArrowLeft className="w-3.5 h-3.5" /> Projects
      </button>

      <div className="p-4 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="flex flex-wrap items-center justify-between gap-2">
          <h2 className="text-base font-bold">{project.name}</h2>
          <span className="text-[11px] px-2.5 py-0.5 rounded-lg bg-blue-50 dark:bg-blue-950/40 text-blue-700 dark:text-blue-300 font-semibold">
            {project.visibleToWholeGroup ? 'Visible to whole group' : 'Restricted to members'}
          </span>
        </div>
        <p className="text-xs text-slate-600 dark:text-slate-400">{project.description}</p>
        <div className="h-2 rounded-full bg-slate-100 dark:bg-slate-800 overflow-hidden">
          <div className="h-full bg-blue-600" style={{ width: `${project.progress}%` }} />
        </div>
        <div className="text-xs text-slate-500">
          {project.startDate} → {project.dueDate} · {project.progress}% complete
        </div>
        <div className="flex flex-wrap gap-1.5 pt-1">
          {project.members.map((m) => (
            <button
              key={m.userId}
              type="button"
              onClick={() => navigate('profile', { userId: m.userId })}
              className="px-2.5 py-1 rounded-xl text-xs border border-slate-200 dark:border-slate-800 hover:bg-slate-50 dark:hover:bg-slate-800"
            >
              {usersById[m.userId]?.displayName ?? m.userId} ({m.role})
            </button>
          ))}
        </div>
      </div>

      <SectionHeader title={`Related Lists (${projectLists.length})`} />
      <div className="space-y-2">
        {projectLists.map((l) => (
          <button
            key={l.id}
            type="button"
            onClick={() => navigate('list-detail', { listId: l.id })}
            className="w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
          >
            <div className="text-sm font-semibold">{l.name}</div>
            <div className="text-xs text-slate-500">{l.visibilityLabel}</div>
          </button>
        ))}
      </div>

      <SectionHeader
        title={`Project Tasks (${projectTasks.length})`}
        action={
          <button
            type="button"
            onClick={() => navigate('timeline')}
            className="text-xs font-semibold text-blue-600"
          >
            Timeline
          </button>
        }
      />
      <div className="space-y-2.5">
        {projectTasks.map((t) => (
          <TaskCardRow key={t.id} task={t} />
        ))}
      </div>
    </div>
  );
};

export const SearchView: React.FC = () => {
  const { visibleTasks, visibleLists, visibleProjects, comments, navigate } = useAppState();
  const [query, setQuery] = useState('');
  const [scope, setScope] = useState<'all' | 'tasks' | 'lists' | 'projects' | 'comments'>('all');
  const q = query.trim().toLowerCase();

  const tasks = visibleTasks.filter(
    (t) => !q || t.title.toLowerCase().includes(q) || t.description.toLowerCase().includes(q),
  );
  const lists = visibleLists.filter(
    (l) => !q || l.name.toLowerCase().includes(q) || l.description.toLowerCase().includes(q),
  );
  const projects = visibleProjects.filter(
    (p) => !q || p.name.toLowerCase().includes(q) || p.description.toLowerCase().includes(q),
  );
  const visibleIds = new Set(visibleTasks.map((t) => t.id));
  const matchedComments = comments.filter(
    (c) => visibleIds.has(c.taskId) && (!q || c.text.toLowerCase().includes(q)),
  );

  return (
    <div className="space-y-4 pb-8">
      <div className="relative">
        <Search className="w-4 h-4 text-slate-400 absolute left-3 top-3" />
        <input
          type="text"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search visible tasks, lists, projects, comments..."
          className="w-full pl-9 pr-3 py-2.5 text-xs rounded-2xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        />
      </div>

      <div className="flex gap-1.5 overflow-x-auto pb-1">
        {(
          [
            ['all', 'All'],
            ['tasks', `Tasks (${tasks.length})`],
            ['lists', `Lists (${lists.length})`],
            ['projects', `Projects (${projects.length})`],
            ['comments', `Comments (${matchedComments.length})`],
          ] as const
        ).map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setScope(id)}
            className={`px-3 py-1 rounded-xl text-xs font-semibold whitespace-nowrap border ${
              scope === id
                ? 'bg-blue-600 text-white border-blue-600'
                : 'bg-white dark:bg-slate-900 border-slate-200 dark:border-slate-800'
            }`}
          >
            {label}
          </button>
        ))}
      </div>

      {(scope === 'all' || scope === 'tasks') && tasks.length > 0 && (
        <div className="space-y-2">
          <SectionHeader title={`Tasks (${tasks.length})`} />
          {tasks.map((t) => (
            <TaskCardRow key={t.id} task={t} />
          ))}
        </div>
      )}

      {(scope === 'all' || scope === 'lists') && lists.length > 0 && (
        <div className="space-y-2">
          <SectionHeader title={`Lists (${lists.length})`} />
          {lists.map((l) => (
            <button
              key={l.id}
              type="button"
              onClick={() => navigate('list-detail', { listId: l.id })}
              className="block w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-sm font-semibold"
            >
              {l.name}
            </button>
          ))}
        </div>
      )}

      {(scope === 'all' || scope === 'projects') && projects.length > 0 && (
        <div className="space-y-2">
          <SectionHeader title={`Projects (${projects.length})`} />
          {projects.map((p) => (
            <button
              key={p.id}
              type="button"
              onClick={() => navigate('project-detail', { projectId: p.id })}
              className="block w-full text-left p-3.5 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-sm font-semibold"
            >
              {p.name}
            </button>
          ))}
        </div>
      )}

      {(scope === 'all' || scope === 'comments') && matchedComments.length > 0 && (
        <div className="space-y-2">
          <SectionHeader title={`Comments (${matchedComments.length})`} />
          {matchedComments.map((c) => (
            <button
              key={c.id}
              type="button"
              onClick={() => navigate('task-detail', { taskId: c.taskId })}
              className="block w-full text-left p-3 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-xs"
            >
              {c.text}
            </button>
          ))}
        </div>
      )}
    </div>
  );
};

export const NewTaskModal: React.FC = () => {
  const {
    isNewTaskModalOpen,
    setNewTaskModalOpen,
    visibleLists,
    visibleProjects,
    categories,
    createTask,
  } = useAppState();
  const [title, setTitle] = useState('');
  const [description, setDescription] = useState('');
  const [listId, setListId] = useState(visibleLists[0]?.id ?? 'lst-flood-ops');
  const [projectId, setProjectId] = useState('');
  const [priority, setPriority] = useState<TaskPriority>('medium');
  const [categoryId, setCategoryId] = useState(categories[0]?.id ?? 'cat-field');
  const [dueDate, setDueDate] = useState('2026-12-16');
  const [restricted, setRestricted] = useState(false);

  if (!isNewTaskModalOpen) return null;

  return (
    <div className="fixed inset-0 z-50 bg-slate-950/50 flex items-end sm:items-center justify-center">
      <div className="w-full max-w-md max-h-[90vh] overflow-y-auto rounded-t-3xl sm:rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-5 space-y-3">
        <div className="flex items-center justify-between">
          <h3 className="text-base font-bold flex items-center gap-2">
            <Sparkles className="w-4 h-4 text-blue-600" /> New Demo Task
          </h3>
          <button
            type="button"
            onClick={() => setNewTaskModalOpen(false)}
            className="p-1 rounded-lg hover:bg-slate-100 dark:hover:bg-slate-800"
          >
            <X className="w-4 h-4" />
          </button>
        </div>
        <input
          type="text"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="Task title"
          className="w-full px-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
        />
        <textarea
          value={description}
          onChange={(e) => setDescription(e.target.value)}
          placeholder="Description"
          rows={2}
          className="w-full px-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
        />
        <div className="grid grid-cols-2 gap-2">
          <select
            value={listId}
            onChange={(e) => setListId(e.target.value)}
            className="px-2.5 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
          >
            {visibleLists.map((l) => (
              <option key={l.id} value={l.id}>
                {l.name}
              </option>
            ))}
          </select>
          <select
            value={projectId}
            onChange={(e) => setProjectId(e.target.value)}
            className="px-2.5 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
          >
            <option value="">No project</option>
            {visibleProjects.map((p) => (
              <option key={p.id} value={p.id}>
                {p.name}
              </option>
            ))}
          </select>
          <select
            value={priority}
            onChange={(e) => setPriority(e.target.value as TaskPriority)}
            className="px-2.5 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
          >
            {(Object.keys(TASK_PRIORITY_LABELS) as TaskPriority[]).map((p) => (
              <option key={p} value={p}>
                {TASK_PRIORITY_LABELS[p]}
              </option>
            ))}
          </select>
          <select
            value={categoryId}
            onChange={(e) => setCategoryId(e.target.value)}
            className="px-2.5 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
          >
            {categories.map((c) => (
              <option key={c.id} value={c.id}>
                {c.name}
              </option>
            ))}
          </select>
        </div>
        <div className="flex items-center justify-between gap-3">
          <input
            type="date"
            value={dueDate}
            onChange={(e) => setDueDate(e.target.value)}
            className="px-3 py-1.5 text-xs rounded-xl border border-slate-300 dark:border-slate-700 bg-transparent"
          />
          <label className="flex items-center gap-2 text-xs">
            <input
              type="checkbox"
              checked={restricted}
              onChange={(e) => setRestricted(e.target.checked)}
            />
            Restricted task
          </label>
        </div>
        <div className="flex gap-2 pt-2">
          <button
            type="button"
            onClick={() => setNewTaskModalOpen(false)}
            className="flex-1 py-2 text-xs rounded-xl border border-slate-300 dark:border-slate-700"
          >
            Cancel
          </button>
          <button
            type="button"
            onClick={() => {
              if (!title.trim()) return;
              createTask({
                title,
                description,
                listId,
                projectId: projectId || undefined,
                priority,
                categoryId,
                startDate: DEMO_TODAY,
                dueDate,
                dueTime: '17:00',
                assigneeIds: [],
                collaboratorIds: [],
                reviewerIds: [],
                watcherIds: [],
                restricted,
              });
              setTitle('');
              setDescription('');
              setNewTaskModalOpen(false);
            }}
            className="flex-1 py-2 text-xs font-semibold rounded-xl bg-blue-600 text-white"
          >
            Save Demo Task
          </button>
        </div>
      </div>
    </div>
  );
};

export const MobileIcons = { Calendar, FileText, Plus, Users };
