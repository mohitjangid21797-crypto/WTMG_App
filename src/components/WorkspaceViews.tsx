import React, { useMemo, useState } from 'react';
import {
  CheckCircle2,
  FolderKanban,
  ListTodo,
  Lock,
  MessageSquare,
  Plus,
  Search,
  ShieldAlert,
  Sparkles,
  Users,
} from 'lucide-react';
import { DEMO_TODAY } from '../data/demo/demoData';
import {
  ACADEMIC_RANK_LABELS,
  AcademicRank,
  REVIEW_DECISION_LABELS,
  ReviewDecision,
  TASK_PRIORITY_LABELS,
  TASK_STATUS_LABELS,
  Task,
  TaskPriority,
  TaskStatus,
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
      className="w-full text-left p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400 dark:hover:border-blue-600 transition-colors"
    >
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <div className="flex flex-wrap items-center gap-2">
            <h3 className="text-sm font-semibold text-slate-900 dark:text-slate-100 truncate">
              {task.title}
            </h3>
            {task.restricted && <RestrictedIndicator />}
          </div>
          <p className="mt-1 text-xs text-slate-500 dark:text-slate-400 truncate">
            {[category?.name, list?.name].filter(Boolean).join(' · ')}
            {task.subtasks.length > 0 &&
              ` · ${task.subtasks.filter((s) => s.completed).length}/${task.subtasks.length} subtasks`}
          </p>
        </div>
        {assignee && <UserAvatar user={assignee} size="sm" />}
      </div>
      <div className="mt-3 flex flex-wrap items-center justify-between gap-2">
        <div className="flex flex-wrap items-center gap-3">
          <StatusLabel status={task.status} />
          <PriorityLabel priority={task.priority} />
        </div>
        <span
          className={`text-xs font-medium tabular-nums ${
            isOverdue ? 'text-red-600 dark:text-red-400 font-semibold' : 'text-slate-500 dark:text-slate-400'
          }`}
        >
          Due {task.dueDate} · {task.dueTime}
          {isOverdue ? ' (Overdue)' : ''} · {task.progress}%
        </span>
      </div>
    </button>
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
    setNewTaskModalOpen,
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
    <div className="space-y-6">
      <div className="grid grid-cols-2 lg:grid-cols-4 gap-3">
        {[
          { label: 'Due Today', value: todaysTasks.length, route: 'my-tasks' as const },
          { label: 'Overdue', value: overdueTasks.length, route: 'my-tasks' as const },
          { label: 'Reviews', value: reviewsAwaiting.length, route: 'my-tasks' as const },
          { label: 'Projects', value: visibleProjects.length, route: 'projects' as const },
        ].map((kpi) => (
          <button
            key={kpi.label}
            type="button"
            onClick={() => navigate(kpi.route)}
            className="text-left p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400 transition-colors"
          >
            <div className="text-2xl font-bold tabular-nums text-blue-700 dark:text-blue-400">
              {kpi.value}
            </div>
            <div className="mt-1 text-xs font-medium text-slate-600 dark:text-slate-400">
              {kpi.label}
            </div>
          </button>
        ))}
      </div>

      {isSeniorAcademicRank(currentUser.academicRank) && (
        <div className="p-4 rounded-xl border border-blue-200 dark:border-blue-900/60 bg-blue-50/70 dark:bg-blue-950/30">
          <div className="flex flex-wrap items-center justify-between gap-3">
            <div>
              <h3 className="text-sm font-semibold text-slate-900 dark:text-slate-100">
                Senior Group Overview ({ACADEMIC_RANK_LABELS[currentUser.academicRank]})
              </h3>
              <p className="mt-0.5 text-xs text-slate-600 dark:text-slate-400">
                {users.length} active members ·{' '}
                {visibleTasks.filter((t) => t.status === 'done').length} of{' '}
                {visibleTasks.length} visible tasks done · {visibleLists.length} visible lists
                (personal & restricted items stay private).
              </p>
            </div>
            <div className="flex gap-2">
              <button
                type="button"
                onClick={() => navigate('reports')}
                className="px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
              >
                Group Reports
              </button>
              <button
                type="button"
                onClick={() => navigate('team')}
                className="px-3 py-1.5 text-xs font-medium rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
              >
                Team Hierarchy
              </button>
            </div>
          </div>
        </div>
      )}

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <section className="space-y-3">
          <SectionHeader
            title="Today's & Overdue Tasks"
            subtitle={`Reference day ${DEMO_TODAY}`}
            action={
              <button
                type="button"
                onClick={() => setNewTaskModalOpen(true)}
                className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-blue-600 text-white hover:bg-blue-700"
              >
                <Plus className="w-3.5 h-3.5" /> New Task
              </button>
            }
          />
          {todaysTasks.length + overdueTasks.length === 0 ? (
            <EmptyState
              title="All caught up"
              description="No visible tasks are overdue or due today for this demo user."
            />
          ) : (
            <div className="space-y-2.5">
              {[...overdueTasks, ...todaysTasks].map((task) => (
                <TaskCardRow key={task.id} task={task} />
              ))}
            </div>
          )}
        </section>

        <section className="space-y-3">
          <SectionHeader title="Reviews & Upcoming Deadlines" />
          <div className="space-y-2.5">
            {reviewsAwaiting.map((task) => (
              <TaskCardRow key={task.id} task={task} />
            ))}
            {upcoming.map((task) => (
              <TaskCardRow key={task.id} task={task} />
            ))}
          </div>
        </section>
      </div>

      <section className="space-y-3">
        <SectionHeader title="Recent Activity" subtitle="Latest local demo comments & updates" />
        <div className="rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 divide-y divide-slate-200 dark:divide-slate-800">
          {comments.slice(0, 5).map((c) => {
            const author = usersById[c.authorId];
            return (
              <button
                key={c.id}
                type="button"
                onClick={() => navigate('task-detail', { taskId: c.taskId })}
                className="w-full text-left px-4 py-3 flex items-start gap-3 hover:bg-slate-50 dark:hover:bg-slate-800/40"
              >
                <UserAvatar user={author} size="sm" />
                <div className="min-w-0 flex-1">
                  <p className="text-sm text-slate-800 dark:text-slate-200">{c.text}</p>
                  <p className="mt-0.5 text-xs text-slate-500 dark:text-slate-400">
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
  const { currentUser, visibleTasks, setNewTaskModalOpen } = useAppState();
  const [scope, setScope] = useState<'assigned_to' | 'assigned_by' | 'collab' | 'review' | 'watched'>('assigned_to');
  const [statusFilter, setStatusFilter] = useState<'all' | TaskStatus>('all');
  const [priorityFilter, setPriorityFilter] = useState<'all' | TaskPriority>('all');

  const scoped = useMemo(() => {
    return visibleTasks.filter((t) => {
      if (scope === 'assigned_to' && !t.assigneeIds.includes(currentUser.id)) return false;
      if (scope === 'assigned_by' && t.ownerId !== currentUser.id) return false;
      if (scope === 'collab' && !t.collaboratorIds.includes(currentUser.id)) return false;
      if (scope === 'review' && !t.reviewerIds.includes(currentUser.id)) return false;
      if (scope === 'watched' && !t.watcherIds.includes(currentUser.id)) return false;
      if (statusFilter !== 'all' && t.status !== statusFilter) return false;
      if (priorityFilter !== 'all' && t.priority !== priorityFilter) return false;
      return true;
    });
  }, [visibleTasks, scope, currentUser.id, statusFilter, priorityFilter]);

  return (
    <div className="space-y-4">
      <SectionHeader
        title="My Tasks"
        subtitle="Filtered by participation role and demo visibility rules"
        action={
          <button
            type="button"
            onClick={() => setNewTaskModalOpen(true)}
            className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-lg text-xs font-semibold bg-blue-600 text-white hover:bg-blue-700"
          >
            <Plus className="w-3.5 h-3.5" /> New Task
          </button>
        }
      />

      <div className="flex flex-wrap gap-2">
        {(
          [
            ['assigned_to', 'Assigned to me'],
            ['assigned_by', 'Assigned by me'],
            ['collab', 'Collaborations'],
            ['review', 'Reviews'],
            ['watched', 'Watched'],
          ] as const
        ).map(([id, label]) => (
          <button
            key={id}
            type="button"
            onClick={() => setScope(id)}
            className={`px-3 py-1.5 rounded-lg text-xs font-medium border ${
              scope === id
                ? 'bg-blue-600 text-white border-blue-600'
                : 'bg-white dark:bg-slate-900 border-slate-200 dark:border-slate-800 text-slate-700 dark:text-slate-300'
            }`}
          >
            {label}
          </button>
        ))}

        <select
          value={statusFilter}
          onChange={(e) => setStatusFilter(e.target.value as 'all' | TaskStatus)}
          className="px-3 py-1.5 rounded-lg text-xs border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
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
          className="px-3 py-1.5 rounded-lg text-xs border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
        >
          <option value="all">All priorities</option>
          {(Object.keys(TASK_PRIORITY_LABELS) as TaskPriority[]).map((p) => (
            <option key={p} value={p}>
              {TASK_PRIORITY_LABELS[p]}
            </option>
          ))}
        </select>
      </div>

      {scoped.length === 0 ? (
        <EmptyState
          title="No matching tasks"
          description="Try switching filters or choosing another simulated team member."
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
    categoriesById,
    usersById,
    comments,
    updateTask,
    toggleSubtask,
    addComment,
    recordReviewDecision,
    navigate,
  } = useAppState();
  const [commentText, setCommentText] = useState('');
  const [reviewNote, setReviewNote] = useState('');

  const task =
    (routeParams.taskId && tasksById[routeParams.taskId]) || visibleTasks[0];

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

  const userNames = (ids: string[]) =>
    ids.length === 0
      ? 'None'
      : ids.map((id) => usersById[id]?.displayName ?? id).join(', ');

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <button
          type="button"
          onClick={() => navigate('my-tasks')}
          className="text-xs font-medium text-blue-600 dark:text-blue-400 hover:underline"
        >
          ← Back to My Tasks
        </button>
        {task.restricted && <RestrictedIndicator />}
      </div>

      <div className="p-5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-4">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <h2 className="text-xl font-bold text-slate-900 dark:text-slate-100">
              {task.title}
            </h2>
            <p className="mt-1 text-sm text-slate-600 dark:text-slate-400">
              {task.description}
            </p>
          </div>
          <select
            value={task.status}
            onChange={(e) =>
              updateTask(task.id, { status: e.target.value as TaskStatus })
            }
            className="px-3 py-1.5 rounded-lg text-xs font-medium border border-slate-300 dark:border-slate-700 bg-slate-50 dark:bg-slate-800"
          >
            {(Object.keys(TASK_STATUS_LABELS) as TaskStatus[]).map((s) => (
              <option key={s} value={s}>
                {TASK_STATUS_LABELS[s]}
              </option>
            ))}
          </select>
        </div>

        <div>
          <div className="flex justify-between text-xs text-slate-500 mb-1">
            <span>
              {category?.name ?? task.categoryId} · {list?.name ?? task.listId} · Start{' '}
              {task.startDate} · Due {task.dueDate} {task.dueTime}
            </span>
            <span className="font-semibold text-blue-600">{task.progress}%</span>
          </div>
          <div className="h-2 rounded-full bg-slate-200 dark:bg-slate-800 overflow-hidden">
            <div
              className="h-full bg-blue-600 transition-all"
              style={{ width: `${task.progress}%` }}
            />
          </div>
        </div>

        <div className="grid grid-cols-1 md:grid-cols-2 gap-2 text-xs text-slate-600 dark:text-slate-400 pt-2 border-t border-slate-200 dark:border-slate-800">
          <div>
            <strong className="text-slate-900 dark:text-slate-200">Owner:</strong>{' '}
            {usersById[task.ownerId]?.displayName ?? task.ownerId}
          </div>
          <div>
            <strong className="text-slate-900 dark:text-slate-200">Assignees:</strong>{' '}
            {userNames(task.assigneeIds)}
          </div>
          <div>
            <strong className="text-slate-900 dark:text-slate-200">Collaborators:</strong>{' '}
            {userNames(task.collaboratorIds)}
          </div>
          <div>
            <strong className="text-slate-900 dark:text-slate-200">Reviewers:</strong>{' '}
            {userNames(task.reviewerIds)}
          </div>
          <div>
            <strong className="text-slate-900 dark:text-slate-200">Watchers:</strong>{' '}
            {userNames(task.watcherIds)}
          </div>
          <div>
            <strong className="text-slate-900 dark:text-slate-200">Dependencies:</strong>{' '}
            {task.dependencyIds.length === 0 ? 'None' : task.dependencyIds.join(', ')}
          </div>
        </div>
      </div>

      <div className="grid grid-cols-1 lg:grid-cols-2 gap-5">
        <div className="p-5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
          <h3 className="text-sm font-semibold">Subtasks ({task.subtasks.length})</h3>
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

          <div className="pt-3 border-t border-slate-200 dark:border-slate-800 space-y-2">
            <h4 className="text-xs font-semibold uppercase tracking-wide text-slate-500">
              Demo Attachments ({task.attachments.length})
            </h4>
            {task.attachments.length === 0 ? (
              <p className="text-xs text-slate-500">None attached (Demo-only rows).</p>
            ) : (
              task.attachments.map((att) => (
                <div
                  key={att.id}
                  className="flex items-center justify-between text-xs p-2 rounded-lg bg-slate-50 dark:bg-slate-800/50"
                >
                  <span className="font-medium truncate">{att.fileName}</span>
                  <span className="text-slate-500 shrink-0">
                    {att.fileSizeLabel} · Demo only
                  </span>
                </div>
              ))
            )}
          </div>
        </div>

        <div className="p-5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
          <div className="flex items-center justify-between">
            <h3 className="text-sm font-semibold">Review Decision</h3>
            <span className="text-xs font-medium text-blue-600">
              {REVIEW_DECISION_LABELS[task.reviewDecision]}
            </span>
          </div>
          <input
            type="text"
            value={reviewNote}
            onChange={(e) => setReviewNote(e.target.value)}
            placeholder="Optional review note (local demo)..."
            className="w-full px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
          />
          <div className="flex flex-wrap gap-2">
            {(['approved', 'changes_requested', 'rejected'] as ReviewDecision[]).map(
              (d) => (
                <button
                  key={d}
                  type="button"
                  onClick={() => {
                    recordReviewDecision(task.id, d, reviewNote);
                    setReviewNote('');
                  }}
                  className="px-3 py-1.5 rounded-lg text-xs font-medium border border-slate-300 dark:border-slate-700 hover:bg-slate-100 dark:hover:bg-slate-800"
                >
                  {REVIEW_DECISION_LABELS[d]}
                </button>
              ),
            )}
          </div>

          <div className="pt-3 border-t border-slate-200 dark:border-slate-800 space-y-2.5">
            <h4 className="text-sm font-semibold flex items-center gap-1.5">
              <MessageSquare className="w-4 h-4" /> Comments & Activity
            </h4>
            <div className="space-y-2 max-h-48 overflow-y-auto">
              {taskComments.map((c) => (
                <div
                  key={c.id}
                  className="p-2.5 rounded-lg bg-slate-50 dark:bg-slate-800/50 text-xs"
                >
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
                className="flex-1 px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
              />
              <button
                type="button"
                onClick={() => {
                  addComment(task.id, commentText);
                  setCommentText('');
                }}
                className="px-3 py-2 rounded-lg text-xs font-semibold bg-blue-600 text-white"
              >
                Post
              </button>
            </div>
          </div>
        </div>
      </div>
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
    createList,
    createListFromTemplate,
    navigate,
  } = useAppState();
  const [name, setName] = useState('');
  const [listType, setListType] = useState<'personal' | 'work'>('work');
  const [categoryId, setCategoryId] = useState(categories[0]?.id ?? 'cat-field');

  return (
    <div className="space-y-6">
      <SectionHeader
        title="Lists, Categories & Templates"
        subtitle="Personal lists stay private unless shared; Work lists respect senior/team policy."
      />

      <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex flex-wrap gap-2 items-center">
        <input
          type="text"
          value={name}
          onChange={(e) => setName(e.target.value)}
          placeholder="New demo list name..."
          className="flex-1 min-w-48 px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
        />
        <select
          value={listType}
          onChange={(e) => setListType(e.target.value as 'personal' | 'work')}
          className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        >
          <option value="personal">Personal (Private)</option>
          <option value="work">Work List</option>
        </select>
        <select
          value={categoryId}
          onChange={(e) => setCategoryId(e.target.value)}
          className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        >
          {categories.map((c) => (
            <option key={c.id} value={c.id}>
              {c.name}
            </option>
          ))}
        </select>
        <button
          type="button"
          onClick={() => {
            if (!name.trim()) return;
            createList({
              name,
              description: 'Created in local demo workspace.',
              type: listType,
              categoryId,
              sharedWithUserIds: [],
              seniorVisibilityEnabled: listType === 'work',
            });
            setName('');
          }}
          className="px-3 py-2 rounded-lg text-xs font-semibold bg-blue-600 text-white"
        >
          Create List
        </button>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
        {visibleLists.map((list) => {
          const count = visibleTasks.filter((t) => t.listId === list.id).length;
          return (
            <button
              key={list.id}
              type="button"
              onClick={() => navigate('list-detail', { listId: list.id })}
              className="text-left p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400"
            >
              <div className="flex items-center justify-between gap-2">
                <span className="font-semibold text-sm flex items-center gap-2">
                  {list.type === 'personal' ? (
                    <Lock className="w-4 h-4 text-amber-600" />
                  ) : (
                    <ListTodo className="w-4 h-4 text-blue-600" />
                  )}
                  {list.name}
                </span>
                <span className="text-xs font-semibold text-blue-600">{count} tasks</span>
              </div>
              <p className="mt-1 text-xs text-slate-600 dark:text-slate-400">{list.description}</p>
              <p className="mt-2 text-[11px] text-slate-500">
                {list.visibilityLabel} · {categoriesById[list.categoryId]?.name ?? list.categoryId}
              </p>
            </button>
          );
        })}
      </div>

      <SectionHeader title="Templates" subtitle="Create a seeded demo list in one tap" />
      <div className="grid grid-cols-1 md:grid-cols-3 gap-3">
        {templates.map((tpl) => (
          <div
            key={tpl.id}
            className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex flex-col justify-between gap-3"
          >
            <div>
              <h4 className="text-sm font-semibold">{tpl.name}</h4>
              <p className="mt-1 text-xs text-slate-500">{tpl.description}</p>
            </div>
            <button
              type="button"
              onClick={() => {
                const created = createListFromTemplate(tpl.id);
                navigate('list-detail', { listId: created.id });
              }}
              className="px-3 py-1.5 rounded-lg text-xs font-semibold border border-blue-600 text-blue-600 hover:bg-blue-50 dark:hover:bg-blue-950/30"
            >
              Use Template
            </button>
          </div>
        ))}
      </div>
    </div>
  );
};

export const ListDetailView: React.FC = () => {
  const { routeParams, listsById, visibleLists, visibleTasks, navigate } = useAppState();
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
    <div className="space-y-4">
      <button
        type="button"
        onClick={() => navigate('lists')}
        className="text-xs font-medium text-blue-600 hover:underline"
      >
        ← Back to Lists
      </button>
      <SectionHeader title={list.name} subtitle={`${list.visibilityLabel} · ${list.description}`} />
      {tasks.length === 0 ? (
        <EmptyState title="No visible tasks" description="This list currently has no visible tasks." />
      ) : (
        <div className="space-y-2.5">
          {tasks.map((t) => (
            <TaskCardRow key={t.id} task={t} />
          ))}
        </div>
      )}
    </div>
  );
};

export const ProjectsView: React.FC = () => {
  const { visibleProjects, navigate } = useAppState();
  return (
    <div className="space-y-4">
      <SectionHeader
        title="Projects"
        subtitle="Members hold Manager, Member, or Viewer roles independently of academic rank."
      />
      <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
        {visibleProjects.map((p) => (
          <button
            key={p.id}
            type="button"
            onClick={() => navigate('project-detail', { projectId: p.id })}
            className="text-left p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 hover:border-blue-400 space-y-2.5"
          >
            <div className="flex items-center justify-between gap-2">
              <span className="font-semibold text-sm flex items-center gap-2">
                <FolderKanban className="w-4 h-4 text-blue-600" />
                {p.name}
              </span>
              <span className="text-xs font-bold text-blue-600">{p.progress}%</span>
            </div>
            <p className="text-xs text-slate-600 dark:text-slate-400">{p.description}</p>
            <div className="h-1.5 rounded-full bg-slate-200 dark:bg-slate-800 overflow-hidden">
              <div className="h-full bg-blue-600" style={{ width: `${p.progress}%` }} />
            </div>
            <p className="text-[11px] text-slate-500">
              {p.visibilityLabel} · {p.startDate} to {p.dueDate} · {p.members.length} members
            </p>
          </button>
        ))}
      </div>
    </div>
  );
};

export const ProjectDetailView: React.FC = () => {
  const { routeParams, projectsById, visibleProjects, visibleLists, visibleTasks, usersById, navigate } =
    useAppState();
  const project =
    (routeParams.projectId && projectsById[routeParams.projectId]) || visibleProjects[0];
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
    <div className="space-y-5">
      <button
        type="button"
        onClick={() => navigate('projects')}
        className="text-xs font-medium text-blue-600 hover:underline"
      >
        ← Back to Projects
      </button>
      <div className="p-5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 space-y-3">
        <div className="flex items-center justify-between">
          <h2 className="text-xl font-bold">{project.name}</h2>
          <span className="text-xs px-2.5 py-1 rounded-md bg-blue-50 dark:bg-blue-950/40 text-blue-700 dark:text-blue-300 font-medium">
            {project.visibleToWholeGroup ? 'Visible to whole group' : 'Restricted to members'}
          </span>
        </div>
        <p className="text-sm text-slate-600 dark:text-slate-400">{project.description}</p>
        <div className="h-2 rounded-full bg-slate-200 dark:bg-slate-800 overflow-hidden">
          <div className="h-full bg-blue-600" style={{ width: `${project.progress}%` }} />
        </div>
        <div className="flex flex-wrap gap-2 pt-2">
          {project.members.map((m) => (
            <button
              key={m.userId}
              type="button"
              onClick={() => navigate('profile', { userId: m.userId })}
              className="px-2.5 py-1 rounded-lg text-xs border border-slate-200 dark:border-slate-800 hover:bg-slate-50 dark:hover:bg-slate-800"
            >
              {usersById[m.userId]?.displayName ?? m.userId} ({m.role})
            </button>
          ))}
        </div>
      </div>

      <SectionHeader title={`Related Lists (${projectLists.length})`} />
      <div className="grid grid-cols-1 md:grid-cols-2 gap-2.5">
        {projectLists.map((l) => (
          <button
            key={l.id}
            type="button"
            onClick={() => navigate('list-detail', { listId: l.id })}
            className="text-left p-3.5 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900"
          >
            <div className="text-sm font-semibold">{l.name}</div>
            <div className="text-xs text-slate-500">{l.visibilityLabel}</div>
          </button>
        ))}
      </div>

      <SectionHeader title={`Project Tasks (${projectTasks.length})`} />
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
    <div className="space-y-5">
      <SectionHeader title="Search Workspace" subtitle="Searches only items visible to the active demo role." />
      <div className="relative">
        <Search className="w-4 h-4 text-slate-400 absolute left-3 top-3" />
        <input
          type="text"
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          placeholder="Search tasks, lists, projects, comments..."
          className="w-full pl-9 pr-3 py-2 text-sm rounded-xl border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        />
      </div>
      <div className="space-y-2.5">
        <h3 className="text-xs font-semibold uppercase text-slate-500">Tasks ({tasks.length})</h3>
        {tasks.map((t) => (
          <TaskCardRow key={t.id} task={t} />
        ))}
      </div>
      {lists.length > 0 && (
        <div className="space-y-2">
          <h3 className="text-xs font-semibold uppercase text-slate-500">Lists ({lists.length})</h3>
          {lists.map((l) => (
            <button
              key={l.id}
              type="button"
              onClick={() => navigate('list-detail', { listId: l.id })}
              className="block w-full text-left p-3 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-sm font-medium"
            >
              {l.name}
            </button>
          ))}
        </div>
      )}
      {projects.length > 0 && (
        <div className="space-y-2">
          <h3 className="text-xs font-semibold uppercase text-slate-500">Projects ({projects.length})</h3>
          {projects.map((p) => (
            <button
              key={p.id}
              type="button"
              onClick={() => navigate('project-detail', { projectId: p.id })}
              className="block w-full text-left p-3 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-sm font-medium"
            >
              {p.name}
            </button>
          ))}
        </div>
      )}
      {matchedComments.length > 0 && (
        <div className="space-y-2">
          <h3 className="text-xs font-semibold uppercase text-slate-500">Comments ({matchedComments.length})</h3>
          {matchedComments.map((c) => (
            <button
              key={c.id}
              type="button"
              onClick={() => navigate('task-detail', { taskId: c.taskId })}
              className="block w-full text-left p-3 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 text-xs"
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
    <div className="fixed inset-0 z-50 bg-slate-950/50 flex items-center justify-center p-4">
      <div className="w-full max-w-lg rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-5 space-y-3">
        <div className="flex items-center justify-between">
          <h3 className="text-base font-bold flex items-center gap-2">
            <Sparkles className="w-4 h-4 text-blue-600" /> New Demo Task
          </h3>
          <button
            type="button"
            onClick={() => setNewTaskModalOpen(false)}
            className="text-xs text-slate-500 hover:text-slate-900"
          >
            Close
          </button>
        </div>
        <input
          type="text"
          value={title}
          onChange={(e) => setTitle(e.target.value)}
          placeholder="Task title"
          className="w-full px-3 py-2 text-sm rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
        />
        <textarea
          value={description}
          onChange={(e) => setDescription(e.target.value)}
          placeholder="Description"
          rows={2}
          className="w-full px-3 py-2 text-sm rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
        />
        <div className="grid grid-cols-2 gap-2">
          <select
            value={listId}
            onChange={(e) => setListId(e.target.value)}
            className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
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
            className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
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
            className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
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
            className="px-3 py-2 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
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
            className="px-3 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-transparent"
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
        <div className="flex justify-end gap-2 pt-2">
          <button
            type="button"
            onClick={() => setNewTaskModalOpen(false)}
            className="px-3 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700"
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
            className="px-4 py-1.5 text-xs font-semibold rounded-lg bg-blue-600 text-white"
          >
            Save Demo Task
          </button>
        </div>
      </div>
    </div>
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

  return (
    <div className="p-4 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 flex flex-wrap items-center justify-between gap-3">
      <div className="flex items-center gap-3 min-w-0">
        <UserAvatar user={currentUser} size="md" />
        <div className="min-w-0">
          <div className="text-sm font-semibold truncate">{currentUser.displayName}</div>
          <div className="text-xs text-slate-500 flex items-center gap-1.5">
            <ShieldAlert className="w-3.5 h-3.5 text-amber-600 shrink-0" />
            <span className="truncate">
              Simulated client-side role preview only. Real permissions must be enforced by the server.
            </span>
          </div>
        </div>
      </div>
      <div className="flex flex-wrap items-center gap-2">
        <select
          value={currentUser.id}
          onChange={(e) => switchDemoUser(e.target.value)}
          className="px-2.5 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        >
          {users.map((u) => (
            <option key={u.id} value={u.id}>
              {u.displayName}
            </option>
          ))}
        </select>
        <select
          value={currentUser.academicRank}
          onChange={(e) => setSimulatedRank(e.target.value as AcademicRank)}
          className="px-2.5 py-1.5 text-xs rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900"
        >
          {(Object.keys(ACADEMIC_RANK_LABELS) as AcademicRank[]).map((r) => (
            <option key={r} value={r}>
              {ACADEMIC_RANK_LABELS[r]}
            </option>
          ))}
        </select>
        {(['owner', 'developer', 'category_admin'] as const).map((role) => {
          const active = currentUser.adminRoles.some((r) => r === role);
          return (
            <button
              key={role}
              type="button"
              onClick={() => toggleSimulatedAdminRole(role as never)}
              className={`px-2.5 py-1 rounded-lg text-xs font-medium border ${
                active
                  ? 'bg-indigo-600 text-white border-indigo-600'
                  : 'border-slate-300 dark:border-slate-700 text-slate-600 dark:text-slate-300'
              }`}
            >
              {role.replace('_', ' ')}
            </button>
          );
        })}
      </div>
    </div>
  );
};

export const TeamBadgeIcon = Users;
export const DoneIcon = CheckCircle2;
