import React, { createContext, useContext, useEffect, useMemo, useState } from 'react';
import {
  DEMO_APPROVAL_REQUESTS,
  DEMO_GROUP_DETAILS,
  DEMO_RELEASES,
} from '../data/demo/demoData';
import {
  AcademicRank,
  AdminRole,
  AppNotification,
  AppRoute,
  AppUser,
  Category,
  DemoAppRelease,
  DemoGroupDetails,
  ListTemplate,
  NotificationPreferences,
  PendingApprovalRequest,
  Project,
  ReviewDecision,
  Task,
  TaskComment,
  TaskPriority,
  TaskStatus,
  WorkList,
} from '../data/models/types';
import { demoRepositories } from '../data/repositories/demoRepositories';
import { canViewList, canViewProject, canViewTask } from '../data/visibility';

export interface RouteParams {
  taskId?: string;
  listId?: string;
  projectId?: string;
  userId?: string;
  authMode?: 'sign-in' | 'sign-up' | 'confirm-email' | 'reset-password' | 'pending-approval';
  adminTab?:
    | 'approvals'
    | 'people'
    | 'categories'
    | 'group'
    | 'backups'
    | 'releases'
    | 'status';
}

export interface CreateTaskInput {
  title: string;
  description: string;
  listId: string;
  projectId?: string;
  priority: TaskPriority;
  categoryId: string;
  startDate: string;
  dueDate: string;
  dueTime: string;
  assigneeIds: string[];
  collaboratorIds: string[];
  reviewerIds: string[];
  watcherIds: string[];
  restricted: boolean;
}

export interface CreateListInput {
  name: string;
  description: string;
  type: 'personal' | 'work';
  categoryId: string;
  projectId?: string;
  sharedWithUserIds: string[];
  seniorVisibilityEnabled: boolean;
}

interface AppStateContextValue {
  // Navigation
  route: AppRoute;
  routeParams: RouteParams;
  navigate: (route: AppRoute, params?: RouteParams) => void;

  // Theme
  darkMode: boolean;
  toggleDarkMode: () => void;

  // Users & Simulated Role Preview
  users: AppUser[];
  usersById: Record<string, AppUser>;
  currentUser: AppUser;
  switchDemoUser: (userId: string) => void;
  setSimulatedRank: (rank: AcademicRank) => void;
  toggleSimulatedAdminRole: (role: AdminRole) => void;

  // Core Entities (raw + visibility-filtered)
  allTasks: Task[];
  visibleTasks: Task[];
  tasksById: Record<string, Task>;
  allLists: WorkList[];
  visibleLists: WorkList[];
  listsById: Record<string, WorkList>;
  allProjects: Project[];
  visibleProjects: Project[];
  projectsById: Record<string, Project>;
  categories: Category[];
  categoriesById: Record<string, Category>;
  templates: ListTemplate[];
  comments: TaskComment[];

  // Notifications
  notifications: AppNotification[];
  unreadNotificationCount: number;
  notificationPrefs: NotificationPreferences;
  markNotificationRead: (id: string) => void;
  markAllNotificationsRead: () => void;
  updateNotificationPrefs: (patch: Partial<NotificationPreferences>) => void;

  // Task Interactions
  createTask: (input: CreateTaskInput) => Task;
  updateTask: (taskId: string, patch: Partial<Task>) => void;
  toggleSubtask: (taskId: string, subtaskId: string) => void;
  addComment: (taskId: string, text: string) => void;
  recordReviewDecision: (taskId: string, decision: ReviewDecision, notes: string) => void;

  // List Interactions
  createList: (input: CreateListInput) => WorkList;
  updateList: (listId: string, patch: Partial<WorkList>) => void;
  createListFromTemplate: (templateId: string, customName?: string) => WorkList;

  // Admin & Settings (Demo Only)
  approvals: PendingApprovalRequest[];
  resolveApproval: (id: string, status: 'approved' | 'declined') => void;
  updateMemberRoleAndRank: (
    userId: string,
    academicRank: AcademicRank,
    adminRoles: AdminRole[],
  ) => void;
  addCategory: (cat: Omit<Category, 'id'>) => void;
  groupDetails: DemoGroupDetails;
  updateGroupDetails: (patch: Partial<DemoGroupDetails>) => void;
  releases: DemoAppRelease[];
  placeholderServerUrl: string;
  setPlaceholderServerUrl: (url: string) => void;
  updateCurrentUserProfile: (patch: Partial<Pick<AppUser, 'displayName' | 'researchFocus'>>) => void;

  // Global Actions
  isNewTaskModalOpen: boolean;
  setNewTaskModalOpen: (open: boolean) => void;
  resetDemoState: () => void;
  toastMessage: string | null;
  showToast: (msg: string) => void;
}

const AppStateContext = createContext<AppStateContextValue | null>(null);

export const AppStateProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const [route, setRoute] = useState<AppRoute>('home');
  const [routeParams, setRouteParams] = useState<RouteParams>({});
  const [darkMode, setDarkMode] = useState<boolean>(false);

  const [users, setUsers] = useState<AppUser[]>(() => demoRepositories.users.getUsers());
  const [currentUserId, setCurrentUserId] = useState<string>('usr-priya');

  const [allTasks, setAllTasks] = useState<Task[]>(() => demoRepositories.tasks.getTasks());
  const [comments, setComments] = useState<TaskComment[]>(() =>
    demoRepositories.tasks.getComments(),
  );
  const [allLists, setAllLists] = useState<WorkList[]>(() => demoRepositories.lists.getLists());
  const [categories, setCategories] = useState<Category[]>(() =>
    demoRepositories.lists.getCategories(),
  );
  const [templates] = useState<ListTemplate[]>(() => demoRepositories.lists.getTemplates());
  const [allProjects] = useState<Project[]>(() => demoRepositories.projects.getProjects());

  const [notifications, setNotifications] = useState<AppNotification[]>(() =>
    demoRepositories.notifications.getNotifications(),
  );
  const [notificationPrefs, setNotificationPrefs] = useState<NotificationPreferences>(() =>
    demoRepositories.notifications.getPreferences(),
  );

  const [approvals, setApprovals] = useState<PendingApprovalRequest[]>(() =>
    structuredClone(DEMO_APPROVAL_REQUESTS),
  );
  const [groupDetails, setGroupDetails] = useState<DemoGroupDetails>(() =>
    structuredClone(DEMO_GROUP_DETAILS),
  );
  const [releases] = useState<DemoAppRelease[]>(() => structuredClone(DEMO_RELEASES));
  const [placeholderServerUrl, setPlaceholderServerUrl] = useState<string>(
    'https://wtmg-lab-server.example.edu (Not connected)',
  );

  const [isNewTaskModalOpen, setNewTaskModalOpen] = useState(false);
  const [toastMessage, setToastMessage] = useState<string | null>(null);

  useEffect(() => {
    const root = document.documentElement;
    if (darkMode) {
      root.classList.add('dark');
    } else {
      root.classList.remove('dark');
    }
  }, [darkMode]);

  const showToast = (msg: string) => {
    setToastMessage(msg);
    window.setTimeout(() => {
      setToastMessage((prev) => (prev === msg ? null : prev));
    }, 3200);
  };

  const navigate = (nextRoute: AppRoute, params: RouteParams = {}) => {
    setRoute(nextRoute);
    setRouteParams(params);
    window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const usersById = useMemo(
    () => Object.fromEntries(users.map((u) => [u.id, u])),
    [users],
  );

  const currentUser = usersById[currentUserId] ?? users[0];

  const projectsById = useMemo(
    () => Object.fromEntries(allProjects.map((p) => [p.id, p])),
    [allProjects],
  );

  const listsById = useMemo(
    () => Object.fromEntries(allLists.map((l) => [l.id, l])),
    [allLists],
  );

  const tasksById = useMemo(
    () => Object.fromEntries(allTasks.map((t) => [t.id, t])),
    [allTasks],
  );

  const categoriesById = useMemo(
    () => Object.fromEntries(categories.map((c) => [c.id, c])),
    [categories],
  );

  const visibleProjects = useMemo(
    () => allProjects.filter((p) => canViewProject(p, currentUser)),
    [allProjects, currentUser],
  );

  const visibleLists = useMemo(
    () => allLists.filter((l) => canViewList(l, currentUser, usersById, projectsById)),
    [allLists, currentUser, usersById, projectsById],
  );

  const visibleTasks = useMemo(
    () => allTasks.filter((t) => canViewTask(t, currentUser, listsById, usersById, projectsById)),
    [allTasks, currentUser, listsById, usersById, projectsById],
  );

  const unreadNotificationCount = useMemo(
    () => notifications.filter((n) => !n.read).length,
    [notifications],
  );

  const toggleDarkMode = () => setDarkMode((d) => !d);

  const switchDemoUser = (userId: string) => {
    setCurrentUserId(userId);
    const target = usersById[userId];
    if (target) {
      showToast(`Demo profile switched to ${target.displayName}`);
    }
  };

  const setSimulatedRank = (rank: AcademicRank) => {
    setUsers((prev) =>
      prev.map((u) => (u.id === currentUser.id ? { ...u, academicRank: rank } : u)),
    );
    showToast('Simulated academic rank updated for current demo session');
  };

  const toggleSimulatedAdminRole = (role: AdminRole) => {
    setUsers((prev) =>
      prev.map((u) => {
        if (u.id !== currentUser.id) return u;
        const exists = u.adminRoles.includes(role);
        return {
          ...u,
          adminRoles: exists ? u.adminRoles.filter((r) => r !== role) : [...u.adminRoles, role],
        };
      }),
    );
    showToast('Simulated admin role updated (visual preview only)');
  };

  const createTask = (input: CreateTaskInput): Task => {
    const newTask: Task = {
      id: `tsk-${Math.floor(200 + Math.random() * 799)}`,
      title: input.title.trim(),
      description: input.description.trim(),
      listId: input.listId,
      projectId: input.projectId || undefined,
      ownerId: currentUser.id,
      status: 'todo',
      priority: input.priority,
      categoryId: input.categoryId,
      startDate: input.startDate,
      dueDate: input.dueDate,
      dueTime: input.dueTime || '17:00',
      assigneeIds: input.assigneeIds.length > 0 ? input.assigneeIds : [currentUser.id],
      collaboratorIds: input.collaboratorIds,
      reviewerIds: input.reviewerIds,
      watcherIds: input.watcherIds,
      subtasks: [],
      dependencyIds: [],
      restricted: input.restricted,
      progress: 0,
      reviewDecision: 'pending',
      attachments: [],
      updatedAt: '2026-12-12 (Demo)',
    };
    setAllTasks((prev) => [newTask, ...prev]);
    setComments((prev) => [
      {
        id: `cmt-${Date.now()}`,
        taskId: newTask.id,
        authorId: currentUser.id,
        text: 'Created task in local demo workspace.',
        createdAt: '2026-12-12 (Demo)',
        kind: 'activity',
      },
      ...prev,
    ]);
    showToast('Task created locally in demo state');
    return newTask;
  };

  const updateTask = (taskId: string, patch: Partial<Task>) => {
    setAllTasks((prev) =>
      prev.map((t) => {
        if (t.id !== taskId) return t;
        const nextStatus: TaskStatus = patch.status ?? t.status;
        const nextProgress =
          patch.progress !== undefined
            ? patch.progress
            : nextStatus === 'done'
              ? 100
              : t.progress;
        return {
          ...t,
          ...patch,
          status: nextStatus,
          progress: nextProgress,
          updatedAt: '2026-12-12 (Demo)',
        };
      }),
    );
  };

  const toggleSubtask = (taskId: string, subtaskId: string) => {
    setAllTasks((prev) =>
      prev.map((t) => {
        if (t.id !== taskId) return t;
        const subtasks = t.subtasks.map((s) =>
          s.id === subtaskId ? { ...s, completed: !s.completed } : s,
        );
        const completedCount = subtasks.filter((s) => s.completed).length;
        const progress =
          subtasks.length > 0 ? Math.round((completedCount / subtasks.length) * 100) : t.progress;
        return {
          ...t,
          subtasks,
          progress,
          updatedAt: '2026-12-12 (Demo)',
        };
      }),
    );
  };

  const addComment = (taskId: string, text: string) => {
    if (!text.trim()) return;
    const next: TaskComment = {
      id: `cmt-${Date.now()}`,
      taskId,
      authorId: currentUser.id,
      text: text.trim(),
      createdAt: '2026-12-12 (Just now)',
      kind: 'comment',
    };
    setComments((prev) => [...prev, next]);
    showToast('Comment added to local demo thread');
  };

  const recordReviewDecision = (taskId: string, decision: ReviewDecision, notes: string) => {
    setAllTasks((prev) =>
      prev.map((t) => {
        if (t.id !== taskId) return t;
        const nextStatus: TaskStatus =
          decision === 'approved'
            ? 'done'
            : decision === 'changes_requested'
              ? 'in_progress'
              : t.status;
        return {
          ...t,
          reviewDecision: decision,
          reviewNotes: notes.trim() || undefined,
          status: nextStatus,
          progress: decision === 'approved' ? 100 : t.progress,
          updatedAt: '2026-12-12 (Demo)',
        };
      }),
    );
    setComments((prev) => [
      ...prev,
      {
        id: `cmt-${Date.now()}`,
        taskId,
        authorId: currentUser.id,
        text: `Recorded review decision: ${decision.replace('_', ' ')}${notes.trim() ? ` — "${notes.trim()}"` : ''}`,
        createdAt: '2026-12-12 (Just now)',
        kind: 'activity',
      },
    ]);
    showToast('Review decision recorded in local demo state');
  };

  const createList = (input: CreateListInput): WorkList => {
    const newList: WorkList = {
      id: `lst-${Date.now()}`,
      name: input.name.trim(),
      description: input.description.trim(),
      type: input.type,
      ownerId: currentUser.id,
      categoryId: input.categoryId,
      projectId: input.projectId || undefined,
      visibilityLabel:
        input.type === 'personal'
          ? input.sharedWithUserIds.length > 0
            ? 'Personal list · Explicitly shared'
            : 'Personal list · Private to owner'
          : input.seniorVisibilityEnabled
            ? 'Work list · Senior & team visibility'
            : 'Work list · Restricted to selected members',
      sharedWithUserIds: input.sharedWithUserIds,
      seniorVisibilityEnabled: input.type === 'work' ? input.seniorVisibilityEnabled : false,
    };
    setAllLists((prev) => [newList, ...prev]);
    showToast('List created in local demo workspace');
    return newList;
  };

  const updateList = (listId: string, patch: Partial<WorkList>) => {
    setAllLists((prev) =>
      prev.map((l) => {
        if (l.id !== listId) return l;
        const nextType = patch.type ?? l.type;
        const nextShared = patch.sharedWithUserIds ?? l.sharedWithUserIds;
        const nextSenior = nextType === 'work' ? (patch.seniorVisibilityEnabled ?? l.seniorVisibilityEnabled) : false;
        const visibilityLabel =
          nextType === 'personal'
            ? nextShared.length > 0
              ? 'Personal list · Explicitly shared'
              : 'Personal list · Private to owner'
            : nextSenior
              ? 'Work list · Senior & team visibility'
              : 'Work list · Restricted to selected members';
        return {
          ...l,
          ...patch,
          type: nextType,
          seniorVisibilityEnabled: nextSenior,
          visibilityLabel,
        };
      }),
    );
    showToast('List settings updated locally');
  };

  const createListFromTemplate = (templateId: string, customName?: string): WorkList => {
    const tpl = templates.find((t) => t.id === templateId) ?? templates[0];
    const createdList = createList({
      name: customName?.trim() || `${tpl.name} (Demo)`,
      description: tpl.description,
      type: tpl.defaultType,
      categoryId: tpl.categoryId,
      sharedWithUserIds: [],
      seniorVisibilityEnabled: tpl.defaultType === 'work',
    });

    const seededTasks: Task[] = tpl.sampleTaskTitles.map((title, idx) => ({
      id: `tsk-${Date.now()}-${idx}`,
      title,
      description: `Seeded from template "${tpl.name}". Edit or assign in this demo session.`,
      listId: createdList.id,
      ownerId: currentUser.id,
      status: 'todo',
      priority: 'medium',
      categoryId: tpl.categoryId,
      startDate: '2026-12-12',
      dueDate: '2026-12-19',
      dueTime: '17:00',
      assigneeIds: [currentUser.id],
      collaboratorIds: [],
      reviewerIds: [],
      watcherIds: [],
      subtasks: [],
      dependencyIds: [],
      restricted: false,
      progress: 0,
      reviewDecision: 'pending',
      attachments: [],
      updatedAt: '2026-12-12 (Demo)',
    }));
    setAllTasks((prev) => [...seededTasks, ...prev]);
    return createdList;
  };

  const markNotificationRead = (id: string) => {
    setNotifications((prev) => prev.map((n) => (n.id === id ? { ...n, read: true } : n)));
  };

  const markAllNotificationsRead = () => {
    setNotifications((prev) => prev.map((n) => ({ ...n, read: true })));
    showToast('All demo notifications marked as read');
  };

  const updateNotificationPrefs = (patch: Partial<NotificationPreferences>) => {
    setNotificationPrefs((prev) => ({ ...prev, ...patch }));
  };

  const resolveApproval = (id: string, status: 'approved' | 'declined') => {
    setApprovals((prev) => prev.map((a) => (a.id === id ? { ...a, status } : a)));
    showToast(`Demo member request ${status}`);
  };

  const updateMemberRoleAndRank = (
    userId: string,
    academicRank: AcademicRank,
    adminRoles: AdminRole[],
  ) => {
    setUsers((prev) =>
      prev.map((u) => (u.id === userId ? { ...u, academicRank, adminRoles } : u)),
    );
    showToast('Updated member demo rank & admin roles locally');
  };

  const addCategory = (cat: Omit<Category, 'id'>) => {
    const next: Category = { ...cat, id: `cat-${Date.now()}` };
    setCategories((prev) => [...prev, next]);
    showToast('Category added to local demo state');
  };

  const updateGroupDetails = (patch: Partial<DemoGroupDetails>) => {
    setGroupDetails((prev) => ({ ...prev, ...patch }));
    showToast('Group policy details updated locally');
  };

  const updateCurrentUserProfile = (
    patch: Partial<Pick<AppUser, 'displayName' | 'researchFocus'>>,
  ) => {
    setUsers((prev) =>
      prev.map((u) => (u.id === currentUser.id ? { ...u, ...patch } : u)),
    );
    showToast('Demo profile updated locally');
  };

  const resetDemoState = () => {
    setUsers(demoRepositories.users.getUsers());
    setCurrentUserId('usr-priya');
    setAllTasks(demoRepositories.tasks.getTasks());
    setComments(demoRepositories.tasks.getComments());
    setAllLists(demoRepositories.lists.getLists());
    setCategories(demoRepositories.lists.getCategories());
    setNotifications(demoRepositories.notifications.getNotifications());
    setNotificationPrefs(demoRepositories.notifications.getPreferences());
    setApprovals(structuredClone(DEMO_APPROVAL_REQUESTS));
    setGroupDetails(structuredClone(DEMO_GROUP_DETAILS));
    setPlaceholderServerUrl('https://wtmg-lab-server.example.edu (Not connected)');
    showToast('All demo data reset to initial state');
  };

  return (
    <AppStateContext.Provider
      value={{
        route,
        routeParams,
        navigate,
        darkMode,
        toggleDarkMode,
        users,
        usersById,
        currentUser,
        switchDemoUser,
        setSimulatedRank,
        toggleSimulatedAdminRole,
        allTasks,
        visibleTasks,
        tasksById,
        allLists,
        visibleLists,
        listsById,
        allProjects,
        visibleProjects,
        projectsById,
        categories,
        categoriesById,
        templates,
        comments,
        notifications,
        unreadNotificationCount,
        notificationPrefs,
        markNotificationRead,
        markAllNotificationsRead,
        updateNotificationPrefs,
        createTask,
        updateTask,
        toggleSubtask,
        addComment,
        recordReviewDecision,
        createList,
        updateList,
        createListFromTemplate,
        approvals,
        resolveApproval,
        updateMemberRoleAndRank,
        addCategory,
        groupDetails,
        updateGroupDetails,
        releases,
        placeholderServerUrl,
        setPlaceholderServerUrl,
        updateCurrentUserProfile,
        isNewTaskModalOpen,
        setNewTaskModalOpen,
        resetDemoState,
        toastMessage,
        showToast,
      }}
    >
      {children}
    </AppStateContext.Provider>
  );
};

export function useAppState(): AppStateContextValue {
  const ctx = useContext(AppStateContext);
  if (!ctx) throw new Error('useAppState must be used inside AppStateProvider');
  return ctx;
}
