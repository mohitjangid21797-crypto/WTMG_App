import React, { createContext, useContext, useEffect, useMemo, useState } from 'react';
import {
  AVATAR_PALETTE,
  DEMO_APPROVAL_REQUESTS,
  DEMO_GROUP_DETAILS,
  DEMO_NOTIFICATION_PREFS,
  DEMO_RELEASES,
  DEMO_TEMPLATES,
  addDaysIso,
  computeInitials,
  formatTimestamp,
  getTodayIso,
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
  ProjectMember,
  ReviewDecision,
  Task,
  TaskComment,
  TaskPriority,
  TaskStatus,
  WorkList,
} from '../data/models/types';
import { canViewList, canViewProject, canViewTask } from '../data/visibility';

const STORAGE_KEY = 'wtmg_workspace_v1';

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

export interface InitializeWorkspaceInput {
  displayName: string;
  email: string;
  academicRank: AcademicRank;
  researchFocus: string;
  groupName: string;
  institution: string;
  department: string;
}

export interface CreateMemberInput {
  displayName: string;
  email: string;
  academicRank: AcademicRank;
  adminRoles: AdminRole[];
  researchFocus: string;
  supervisorIds: string[];
  coSupervisorIds: string[];
  mentorIds: string[];
}

export interface CreateProjectInput {
  name: string;
  description: string;
  startDate: string;
  dueDate: string;
  visibleToWholeGroup: boolean;
  status: 'active' | 'planning' | 'completed';
  members: ProjectMember[];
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
  dependencyIds?: string[];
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

export interface SubmitApprovalInput {
  displayName: string;
  email: string;
  requestedRank: AcademicRank;
  requestedSupervisorId?: string;
  note: string;
}

interface PersistedWorkspace {
  darkMode: boolean;
  users: AppUser[];
  currentUserId: string;
  allTasks: Task[];
  comments: TaskComment[];
  allLists: WorkList[];
  categories: Category[];
  allProjects: Project[];
  notifications: AppNotification[];
  notificationPrefs: NotificationPreferences;
  approvals: PendingApprovalRequest[];
  groupDetails: DemoGroupDetails;
  releases: DemoAppRelease[];
  placeholderServerUrl: string;
}

function defaultWorkspace(): PersistedWorkspace {
  return {
    darkMode: false,
    users: [],
    currentUserId: '',
    allTasks: [],
    comments: [],
    allLists: [],
    categories: [],
    allProjects: [],
    notifications: [],
    notificationPrefs: structuredClone(DEMO_NOTIFICATION_PREFS),
    approvals: structuredClone(DEMO_APPROVAL_REQUESTS),
    groupDetails: structuredClone(DEMO_GROUP_DETAILS),
    releases: structuredClone(DEMO_RELEASES),
    placeholderServerUrl: '',
  };
}

function loadWorkspace(): PersistedWorkspace {
  const base = defaultWorkspace();
  try {
    const raw = window.localStorage.getItem(STORAGE_KEY);
    if (!raw) return base;
    const parsed = JSON.parse(raw) as Partial<PersistedWorkspace>;
    return {
      darkMode: Boolean(parsed.darkMode),
      users: Array.isArray(parsed.users) ? parsed.users : [],
      currentUserId: typeof parsed.currentUserId === 'string' ? parsed.currentUserId : '',
      allTasks: Array.isArray(parsed.allTasks) ? parsed.allTasks : [],
      comments: Array.isArray(parsed.comments) ? parsed.comments : [],
      allLists: Array.isArray(parsed.allLists) ? parsed.allLists : [],
      categories: Array.isArray(parsed.categories) ? parsed.categories : [],
      allProjects: Array.isArray(parsed.allProjects) ? parsed.allProjects : [],
      notifications: Array.isArray(parsed.notifications) ? parsed.notifications : [],
      notificationPrefs: parsed.notificationPrefs
        ? { ...base.notificationPrefs, ...parsed.notificationPrefs }
        : base.notificationPrefs,
      approvals: Array.isArray(parsed.approvals) ? parsed.approvals : [],
      groupDetails: parsed.groupDetails
        ? { ...base.groupDetails, ...parsed.groupDetails }
        : base.groupDetails,
      releases: Array.isArray(parsed.releases) ? parsed.releases : [],
      placeholderServerUrl:
        typeof parsed.placeholderServerUrl === 'string' ? parsed.placeholderServerUrl : '',
    };
  } catch {
    return base;
  }
}

interface AppStateContextValue {
  // Navigation
  route: AppRoute;
  routeParams: RouteParams;
  navigate: (route: AppRoute, params?: RouteParams) => void;

  // Theme
  darkMode: boolean;
  toggleDarkMode: () => void;

  // Workspace & Users
  hasWorkspace: boolean;
  users: AppUser[];
  usersById: Record<string, AppUser>;
  currentUser: AppUser | null;
  initializeWorkspace: (input: InitializeWorkspaceInput) => void;
  addMember: (input: CreateMemberInput) => AppUser;
  updateMember: (userId: string, patch: Partial<AppUser>) => void;
  removeMember: (userId: string) => void;
  switchDemoUser: (userId: string) => void;
  signInByEmail: (email: string) => boolean;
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
  deleteTask: (taskId: string) => void;
  addSubtask: (taskId: string, title: string) => void;
  toggleSubtask: (taskId: string, subtaskId: string) => void;
  deleteSubtask: (taskId: string, subtaskId: string) => void;
  addAttachment: (taskId: string, fileName: string, fileSizeLabel: string) => void;
  deleteAttachment: (taskId: string, attachmentId: string) => void;
  addComment: (taskId: string, text: string) => void;
  recordReviewDecision: (taskId: string, decision: ReviewDecision, notes: string) => void;

  // List Interactions
  createList: (input: CreateListInput) => WorkList;
  updateList: (listId: string, patch: Partial<WorkList>) => void;
  deleteList: (listId: string) => void;
  createListFromTemplate: (templateId: string, customName?: string) => WorkList;

  // Project Interactions
  createProject: (input: CreateProjectInput) => Project;
  updateProject: (projectId: string, patch: Partial<Project>) => void;
  deleteProject: (projectId: string) => void;

  // Admin, Auth & Settings
  approvals: PendingApprovalRequest[];
  submitApprovalRequest: (input: SubmitApprovalInput) => PendingApprovalRequest;
  resolveApproval: (id: string, status: 'approved' | 'declined') => void;
  updateMemberRoleAndRank: (
    userId: string,
    academicRank: AcademicRank,
    adminRoles: AdminRole[],
  ) => void;
  addCategory: (cat: Omit<Category, 'id'>) => Category;
  deleteCategory: (categoryId: string) => void;
  groupDetails: DemoGroupDetails;
  updateGroupDetails: (patch: Partial<DemoGroupDetails>) => void;
  releases: DemoAppRelease[];
  addRelease: (release: DemoAppRelease) => void;
  placeholderServerUrl: string;
  setPlaceholderServerUrl: (url: string) => void;
  updateCurrentUserProfile: (patch: Partial<Pick<AppUser, 'displayName' | 'researchFocus'>>) => void;

  // Backup & Reset
  exportWorkspaceJson: () => string;
  importWorkspaceJson: (raw: string) => boolean;
  resetDemoState: () => void;

  // Global UI
  isNewTaskModalOpen: boolean;
  setNewTaskModalOpen: (open: boolean) => void;
  toastMessage: string | null;
  showToast: (msg: string) => void;
}

const AppStateContext = createContext<AppStateContextValue | null>(null);

export const AppStateProvider: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const initial = useMemo(() => loadWorkspace(), []);
  const [route, setRoute] = useState<AppRoute>('home');
  const [routeParams, setRouteParams] = useState<RouteParams>({});
  const [darkMode, setDarkMode] = useState<boolean>(initial.darkMode);

  const [users, setUsers] = useState<AppUser[]>(initial.users);
  const [currentUserId, setCurrentUserId] = useState<string>(initial.currentUserId);

  const [allTasks, setAllTasks] = useState<Task[]>(initial.allTasks);
  const [comments, setComments] = useState<TaskComment[]>(initial.comments);
  const [allLists, setAllLists] = useState<WorkList[]>(initial.allLists);
  const [categories, setCategories] = useState<Category[]>(initial.categories);
  const [templates] = useState<ListTemplate[]>(() => structuredClone(DEMO_TEMPLATES));
  const [allProjects, setAllProjects] = useState<Project[]>(initial.allProjects);

  const [notifications, setNotifications] = useState<AppNotification[]>(initial.notifications);
  const [notificationPrefs, setNotificationPrefs] = useState<NotificationPreferences>(
    initial.notificationPrefs,
  );

  const [approvals, setApprovals] = useState<PendingApprovalRequest[]>(initial.approvals);
  const [groupDetails, setGroupDetails] = useState<DemoGroupDetails>(initial.groupDetails);
  const [releases, setReleases] = useState<DemoAppRelease[]>(initial.releases);
  const [placeholderServerUrl, setPlaceholderServerUrl] = useState<string>(
    initial.placeholderServerUrl,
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

  useEffect(() => {
    try {
      const payload: PersistedWorkspace = {
        darkMode,
        users,
        currentUserId,
        allTasks,
        comments,
        allLists,
        categories,
        allProjects,
        notifications,
        notificationPrefs,
        approvals,
        groupDetails,
        releases,
        placeholderServerUrl,
      };
      window.localStorage.setItem(STORAGE_KEY, JSON.stringify(payload));
    } catch {
      // Ignore storage quota errors
    }
  }, [
    darkMode,
    users,
    currentUserId,
    allTasks,
    comments,
    allLists,
    categories,
    allProjects,
    notifications,
    notificationPrefs,
    approvals,
    groupDetails,
    releases,
    placeholderServerUrl,
  ]);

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

  const currentUser: AppUser | null = usersById[currentUserId] ?? users[0] ?? null;
  const hasWorkspace = users.length > 0 && currentUser !== null;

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

  const pushNotification = (
    title: string,
    message: string,
    type: AppNotification['type'],
    targetType?: AppNotification['targetType'],
    targetId?: string,
  ) => {
    const next: AppNotification = {
      id: `ntf-${Date.now()}-${Math.floor(Math.random() * 1000)}`,
      title,
      message,
      type,
      timestamp: formatTimestamp(),
      read: false,
      targetType,
      targetId,
    };
    setNotifications((prev) => [next, ...prev]);
  };

  const toggleDarkMode = () => setDarkMode((d) => !d);

  const initializeWorkspace = (input: InitializeWorkspaceInput) => {
    const id = `usr-${Date.now()}`;
    const owner: AppUser = {
      id,
      displayName: input.displayName.trim(),
      emailPlaceholder: input.email.trim(),
      academicRank: input.academicRank,
      adminRoles: [AdminRole.Owner],
      avatarColor: AVATAR_PALETTE[0],
      initials: computeInitials(input.displayName),
      researchFocus: input.researchFocus.trim(),
      supervisorIds: [],
      coSupervisorIds: [],
      mentorIds: [],
    };
    setUsers([owner]);
    setCurrentUserId(id);
    setGroupDetails((prev) => ({
      ...prev,
      groupName: input.groupName.trim() || `${input.displayName.trim()}'s Research Group`,
      institution: input.institution.trim(),
      department: input.department.trim(),
    }));
    setRoute('home');
    setRouteParams({});
    showToast(`Workspace initialized for ${owner.displayName}`);
  };

  const addMember = (input: CreateMemberInput): AppUser => {
    const id = `usr-${Date.now()}`;
    const color = AVATAR_PALETTE[users.length % AVATAR_PALETTE.length];
    const member: AppUser = {
      id,
      displayName: input.displayName.trim(),
      emailPlaceholder: input.email.trim(),
      academicRank: input.academicRank,
      adminRoles: input.adminRoles,
      avatarColor: color,
      initials: computeInitials(input.displayName),
      researchFocus: input.researchFocus.trim(),
      supervisorIds: input.supervisorIds,
      coSupervisorIds: input.coSupervisorIds,
      mentorIds: input.mentorIds,
    };
    setUsers((prev) => [...prev, member]);
    showToast(`Added ${member.displayName} to research team`);
    return member;
  };

  const updateMember = (userId: string, patch: Partial<AppUser>) => {
    setUsers((prev) =>
      prev.map((u) => {
        if (u.id !== userId) return u;
        const nextName = patch.displayName !== undefined ? patch.displayName : u.displayName;
        return {
          ...u,
          ...patch,
          initials: computeInitials(nextName),
        };
      }),
    );
    showToast('Team member updated');
  };

  const removeMember = (userId: string) => {
    if (users.length <= 1) {
      showToast('Workspace requires at least one member.');
      return;
    }
    const remaining = users.filter((u) => u.id !== userId);
    setUsers(remaining);
    if (currentUserId === userId && remaining[0]) {
      setCurrentUserId(remaining[0].id);
    }
    showToast('Member removed from workspace');
  };

  const switchDemoUser = (userId: string) => {
    setCurrentUserId(userId);
    const target = usersById[userId];
    if (target) {
      showToast(`Active profile switched to ${target.displayName}`);
    }
  };

  const signInByEmail = (email: string): boolean => {
    const normalized = email.trim().toLowerCase();
    const match = users.find((u) => u.emailPlaceholder.trim().toLowerCase() === normalized);
    if (!match) {
      showToast('No workspace member matches that email.');
      return false;
    }
    setCurrentUserId(match.id);
    showToast(`Signed in as ${match.displayName}`);
    return true;
  };

  const setSimulatedRank = (rank: AcademicRank) => {
    if (!currentUser) return;
    setUsers((prev) =>
      prev.map((u) => (u.id === currentUser.id ? { ...u, academicRank: rank } : u)),
    );
    showToast('Academic rank updated');
  };

  const toggleSimulatedAdminRole = (role: AdminRole) => {
    if (!currentUser) return;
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
    showToast('Admin role updated');
  };

  const addCategory = (cat: Omit<Category, 'id'>): Category => {
    const next: Category = { ...cat, id: `cat-${Date.now()}` };
    setCategories((prev) => [...prev, next]);
    showToast(`Category "${next.name}" added`);
    return next;
  };

  const deleteCategory = (categoryId: string) => {
    setCategories((prev) => prev.filter((c) => c.id !== categoryId));
    showToast('Category deleted');
  };

  const createTask = (input: CreateTaskInput): Task => {
    const ownerId = currentUser?.id ?? users[0]?.id ?? '';
    const now = formatTimestamp();
    const newTask: Task = {
      id: `tsk-${Date.now()}`,
      title: input.title.trim(),
      description: input.description.trim(),
      listId: input.listId,
      projectId: input.projectId || undefined,
      ownerId,
      status: 'todo',
      priority: input.priority,
      categoryId: input.categoryId,
      startDate: input.startDate || getTodayIso(),
      dueDate: input.dueDate || addDaysIso(3),
      dueTime: input.dueTime || '17:00',
      assigneeIds: input.assigneeIds.length > 0 ? input.assigneeIds : ownerId ? [ownerId] : [],
      collaboratorIds: input.collaboratorIds,
      reviewerIds: input.reviewerIds,
      watcherIds: input.watcherIds,
      subtasks: [],
      dependencyIds: input.dependencyIds ?? [],
      restricted: input.restricted,
      progress: 0,
      reviewDecision: 'pending',
      attachments: [],
      updatedAt: now,
    };
    setAllTasks((prev) => [newTask, ...prev]);
    if (ownerId) {
      setComments((prev) => [
        {
          id: `cmt-${Date.now()}`,
          taskId: newTask.id,
          authorId: ownerId,
          text: 'Created task.',
          createdAt: now,
          kind: 'activity',
        },
        ...prev,
      ]);
    }
    if (notificationPrefs.assignments) {
      pushNotification(
        `Task created: ${newTask.title}`,
        `Due ${newTask.dueDate} at ${newTask.dueTime}`,
        'assignment',
        'task',
        newTask.id,
      );
    }
    showToast('Task created');
    return newTask;
  };

  const updateTask = (taskId: string, patch: Partial<Task>) => {
    const now = formatTimestamp();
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
          updatedAt: now,
        };
      }),
    );
  };

  const deleteTask = (taskId: string) => {
    setAllTasks((prev) =>
      prev
        .filter((t) => t.id !== taskId)
        .map((t) => ({
          ...t,
          dependencyIds: t.dependencyIds.filter((d) => d !== taskId),
        })),
    );
    setComments((prev) => prev.filter((c) => c.taskId !== taskId));
    setNotifications((prev) => prev.filter((n) => n.targetId !== taskId));
    showToast('Task deleted');
  };

  const addSubtask = (taskId: string, title: string) => {
    const trimmed = title.trim();
    if (!trimmed) return;
    const now = formatTimestamp();
    setAllTasks((prev) =>
      prev.map((t) => {
        if (t.id !== taskId) return t;
        const subtasks = [
          ...t.subtasks,
          { id: `sub-${Date.now()}`, title: trimmed, completed: false },
        ];
        const completedCount = subtasks.filter((s) => s.completed).length;
        const progress = Math.round((completedCount / subtasks.length) * 100);
        return { ...t, subtasks, progress, updatedAt: now };
      }),
    );
  };

  const toggleSubtask = (taskId: string, subtaskId: string) => {
    const now = formatTimestamp();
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
          updatedAt: now,
        };
      }),
    );
  };

  const deleteSubtask = (taskId: string, subtaskId: string) => {
    const now = formatTimestamp();
    setAllTasks((prev) =>
      prev.map((t) => {
        if (t.id !== taskId) return t;
        const subtasks = t.subtasks.filter((s) => s.id !== subtaskId);
        const completedCount = subtasks.filter((s) => s.completed).length;
        const progress =
          subtasks.length > 0 ? Math.round((completedCount / subtasks.length) * 100) : t.progress;
        return { ...t, subtasks, progress, updatedAt: now };
      }),
    );
  };

  const addAttachment = (taskId: string, fileName: string, fileSizeLabel: string) => {
    const trimmed = fileName.trim();
    if (!trimmed) return;
    const now = formatTimestamp();
    const uploaderId = currentUser?.id ?? '';
    setAllTasks((prev) =>
      prev.map((t) => {
        if (t.id !== taskId) return t;
        return {
          ...t,
          attachments: [
            ...t.attachments,
            {
              id: `att-${Date.now()}`,
              fileName: trimmed,
              fileSizeLabel: fileSizeLabel.trim() || 'Attached file',
              uploadedById: uploaderId,
              uploadedAt: now,
            },
          ],
          updatedAt: now,
        };
      }),
    );
    showToast(`Attached ${trimmed}`);
  };

  const deleteAttachment = (taskId: string, attachmentId: string) => {
    const now = formatTimestamp();
    setAllTasks((prev) =>
      prev.map((t) => {
        if (t.id !== taskId) return t;
        return {
          ...t,
          attachments: t.attachments.filter((a) => a.id !== attachmentId),
          updatedAt: now,
        };
      }),
    );
    showToast('Attachment removed');
  };

  const addComment = (taskId: string, text: string) => {
    if (!text.trim() || !currentUser) return;
    const now = formatTimestamp();
    const next: TaskComment = {
      id: `cmt-${Date.now()}`,
      taskId,
      authorId: currentUser.id,
      text: text.trim(),
      createdAt: now,
      kind: 'comment',
    };
    setComments((prev) => [...prev, next]);
    if (notificationPrefs.comments) {
      const taskTitle = tasksById[taskId]?.title ?? 'Task';
      pushNotification(
        `New comment on ${taskTitle}`,
        `${currentUser.displayName}: ${next.text}`,
        'comment',
        'task',
        taskId,
      );
    }
    showToast('Comment posted');
  };

  const recordReviewDecision = (taskId: string, decision: ReviewDecision, notes: string) => {
    if (!currentUser) return;
    const now = formatTimestamp();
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
          updatedAt: now,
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
        createdAt: now,
        kind: 'activity',
      },
    ]);
    if (notificationPrefs.reviews) {
      const taskTitle = tasksById[taskId]?.title ?? 'Task';
      pushNotification(
        `Review ${decision.replace('_', ' ')}`,
        `${currentUser.displayName} reviewed "${taskTitle}".`,
        'review',
        'task',
        taskId,
      );
    }
    showToast('Review decision saved');
  };

  const createList = (input: CreateListInput): WorkList => {
    const ownerId = currentUser?.id ?? users[0]?.id ?? '';
    const newList: WorkList = {
      id: `lst-${Date.now()}`,
      name: input.name.trim(),
      description: input.description.trim(),
      type: input.type,
      ownerId,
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
    showToast(`List "${newList.name}" created`);
    return newList;
  };

  const updateList = (listId: string, patch: Partial<WorkList>) => {
    setAllLists((prev) =>
      prev.map((l) => {
        if (l.id !== listId) return l;
        const nextType = patch.type ?? l.type;
        const nextShared = patch.sharedWithUserIds ?? l.sharedWithUserIds;
        const nextSenior =
          nextType === 'work' ? (patch.seniorVisibilityEnabled ?? l.seniorVisibilityEnabled) : false;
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
    showToast('List settings updated');
  };

  const deleteList = (listId: string) => {
    const taskIdsInList = new Set(allTasks.filter((t) => t.listId === listId).map((t) => t.id));
    setAllLists((prev) => prev.filter((l) => l.id !== listId));
    setAllTasks((prev) => prev.filter((t) => t.listId !== listId));
    setComments((prev) => prev.filter((c) => !taskIdsInList.has(c.taskId)));
    showToast('List and its tasks deleted');
  };

  const createListFromTemplate = (templateId: string, customName?: string): WorkList => {
    const tpl = templates.find((t) => t.id === templateId) ?? templates[0];
    let targetCategory = categories.find(
      (c) => c.id === tpl.categoryId || c.name.toLowerCase() === tpl.categoryId.toLowerCase(),
    );
    if (!targetCategory) {
      targetCategory = addCategory({
        name: tpl.categoryId,
        iconLabel: tpl.categoryId,
        displayColor: '#1D4ED8',
        description: `Created for ${tpl.name}`,
      });
    }

    const createdList = createList({
      name: customName?.trim() || tpl.name,
      description: tpl.description,
      type: tpl.defaultType,
      categoryId: targetCategory.id,
      sharedWithUserIds: [],
      seniorVisibilityEnabled: tpl.defaultType === 'work',
    });

    const ownerId = currentUser?.id ?? users[0]?.id ?? '';
    const today = getTodayIso();
    const due = addDaysIso(7);
    const now = formatTimestamp();

    const seededTasks: Task[] = tpl.sampleTaskTitles.map((title, idx) => ({
      id: `tsk-${Date.now()}-${idx}`,
      title,
      description: `Added from template "${tpl.name}".`,
      listId: createdList.id,
      ownerId,
      status: 'todo',
      priority: 'medium',
      categoryId: targetCategory!.id,
      startDate: today,
      dueDate: due,
      dueTime: '17:00',
      assigneeIds: ownerId ? [ownerId] : [],
      collaboratorIds: [],
      reviewerIds: [],
      watcherIds: [],
      subtasks: [],
      dependencyIds: [],
      restricted: false,
      progress: 0,
      reviewDecision: 'pending',
      attachments: [],
      updatedAt: now,
    }));
    setAllTasks((prev) => [...seededTasks, ...prev]);
    return createdList;
  };

  const createProject = (input: CreateProjectInput): Project => {
    const ownerId = currentUser?.id ?? users[0]?.id ?? '';
    const hasOwnerInMembers = input.members.some((m) => m.userId === ownerId);
    const members: ProjectMember[] =
      ownerId && !hasOwnerInMembers
        ? [{ userId: ownerId, role: 'manager' }, ...input.members]
        : input.members;
    const project: Project = {
      id: `prj-${Date.now()}`,
      name: input.name.trim(),
      description: input.description.trim(),
      ownerId,
      startDate: input.startDate || getTodayIso(),
      dueDate: input.dueDate || addDaysIso(30),
      progress: input.status === 'completed' ? 100 : 0,
      visibleToWholeGroup: input.visibleToWholeGroup,
      visibilityLabel: input.visibleToWholeGroup
        ? 'Visible to whole group'
        : 'Restricted to project members',
      members,
      status: input.status,
    };
    setAllProjects((prev) => [project, ...prev]);
    showToast(`Project "${project.name}" created`);
    return project;
  };

  const updateProject = (projectId: string, patch: Partial<Project>) => {
    setAllProjects((prev) =>
      prev.map((p) => {
        if (p.id !== projectId) return p;
        const visible = patch.visibleToWholeGroup ?? p.visibleToWholeGroup;
        return {
          ...p,
          ...patch,
          visibleToWholeGroup: visible,
          visibilityLabel: visible
            ? 'Visible to whole group'
            : 'Restricted to project members',
        };
      }),
    );
    showToast('Project updated');
  };

  const deleteProject = (projectId: string) => {
    setAllProjects((prev) => prev.filter((p) => p.id !== projectId));
    setAllLists((prev) =>
      prev.map((l) => (l.projectId === projectId ? { ...l, projectId: undefined } : l)),
    );
    setAllTasks((prev) =>
      prev.map((t) => (t.projectId === projectId ? { ...t, projectId: undefined } : t)),
    );
    showToast('Project deleted');
  };

  const markNotificationRead = (id: string) => {
    setNotifications((prev) => prev.map((n) => (n.id === id ? { ...n, read: true } : n)));
  };

  const markAllNotificationsRead = () => {
    setNotifications((prev) => prev.map((n) => ({ ...n, read: true })));
    showToast('All notifications marked as read');
  };

  const updateNotificationPrefs = (patch: Partial<NotificationPreferences>) => {
    setNotificationPrefs((prev) => ({ ...prev, ...patch }));
  };

  const submitApprovalRequest = (input: SubmitApprovalInput): PendingApprovalRequest => {
    const req: PendingApprovalRequest = {
      id: `apr-${Date.now()}`,
      displayName: input.displayName.trim(),
      emailPlaceholder: input.email.trim(),
      requestedRank: input.requestedRank,
      requestedSupervisorId: input.requestedSupervisorId || undefined,
      submittedAt: formatTimestamp(),
      note: input.note.trim(),
      status: 'pending',
    };
    setApprovals((prev) => [req, ...prev]);
    pushNotification(
      'New membership request',
      `${req.displayName} requested to join (${req.requestedRank}).`,
      'assignment',
      'admin',
    );
    showToast('Membership request submitted for review');
    return req;
  };

  const resolveApproval = (id: string, status: 'approved' | 'declined') => {
    const target = approvals.find((a) => a.id === id);
    setApprovals((prev) => prev.map((a) => (a.id === id ? { ...a, status } : a)));
    if (status === 'approved' && target) {
      const alreadyExists = users.some(
        (u) =>
          u.emailPlaceholder.trim().toLowerCase() ===
          target.emailPlaceholder.trim().toLowerCase(),
      );
      if (!alreadyExists) {
        addMember({
          displayName: target.displayName,
          email: target.emailPlaceholder,
          academicRank: target.requestedRank,
          adminRoles: [],
          researchFocus: target.note || 'Research Group Member',
          supervisorIds: target.requestedSupervisorId ? [target.requestedSupervisorId] : [],
          coSupervisorIds: [],
          mentorIds: [],
        });
      }
    }
    showToast(`Member request ${status}`);
  };

  const updateMemberRoleAndRank = (
    userId: string,
    academicRank: AcademicRank,
    adminRoles: AdminRole[],
  ) => {
    setUsers((prev) =>
      prev.map((u) => (u.id === userId ? { ...u, academicRank, adminRoles } : u)),
    );
    showToast('Updated member rank & admin roles');
  };

  const updateGroupDetails = (patch: Partial<DemoGroupDetails>) => {
    setGroupDetails((prev) => ({ ...prev, ...patch }));
    showToast('Group details updated');
  };

  const addRelease = (release: DemoAppRelease) => {
    setReleases((prev) => [release, ...prev]);
    showToast(`Added release v${release.version}`);
  };

  const updateCurrentUserProfile = (
    patch: Partial<Pick<AppUser, 'displayName' | 'researchFocus'>>,
  ) => {
    if (!currentUser) return;
    setUsers((prev) =>
      prev.map((u) =>
        u.id === currentUser.id
          ? {
              ...u,
              ...patch,
              initials:
                patch.displayName !== undefined
                  ? computeInitials(patch.displayName)
                  : u.initials,
            }
          : u,
      ),
    );
    showToast('Profile updated');
  };

  const exportWorkspaceJson = (): string => {
    const payload: PersistedWorkspace = {
      darkMode,
      users,
      currentUserId,
      allTasks,
      comments,
      allLists,
      categories,
      allProjects,
      notifications,
      notificationPrefs,
      approvals,
      groupDetails,
      releases,
      placeholderServerUrl,
    };
    return JSON.stringify(payload, null, 2);
  };

  const importWorkspaceJson = (raw: string): boolean => {
    try {
      const parsed = JSON.parse(raw) as Partial<PersistedWorkspace>;
      if (!Array.isArray(parsed.users) || parsed.users.length === 0) {
        showToast('Backup must contain at least one workspace member.');
        return false;
      }
      setDarkMode(Boolean(parsed.darkMode));
      setUsers(parsed.users);
      setCurrentUserId(parsed.currentUserId || parsed.users[0].id);
      setAllTasks(Array.isArray(parsed.allTasks) ? parsed.allTasks : []);
      setComments(Array.isArray(parsed.comments) ? parsed.comments : []);
      setAllLists(Array.isArray(parsed.allLists) ? parsed.allLists : []);
      setCategories(Array.isArray(parsed.categories) ? parsed.categories : []);
      setAllProjects(Array.isArray(parsed.allProjects) ? parsed.allProjects : []);
      setNotifications(Array.isArray(parsed.notifications) ? parsed.notifications : []);
      if (parsed.notificationPrefs) {
        setNotificationPrefs({ ...DEMO_NOTIFICATION_PREFS, ...parsed.notificationPrefs });
      }
      setApprovals(Array.isArray(parsed.approvals) ? parsed.approvals : []);
      if (parsed.groupDetails) {
        setGroupDetails({ ...DEMO_GROUP_DETAILS, ...parsed.groupDetails });
      }
      setReleases(Array.isArray(parsed.releases) ? parsed.releases : []);
      setPlaceholderServerUrl(
        typeof parsed.placeholderServerUrl === 'string' ? parsed.placeholderServerUrl : '',
      );
      setRoute('home');
      setRouteParams({});
      showToast('Workspace restored from backup');
      return true;
    } catch {
      showToast('Invalid backup JSON file.');
      return false;
    }
  };

  const resetDemoState = () => {
    const clean = defaultWorkspace();
    setDarkMode(clean.darkMode);
    setUsers(clean.users);
    setCurrentUserId(clean.currentUserId);
    setAllTasks(clean.allTasks);
    setComments(clean.comments);
    setAllLists(clean.allLists);
    setCategories(clean.categories);
    setAllProjects(clean.allProjects);
    setNotifications(clean.notifications);
    setNotificationPrefs(clean.notificationPrefs);
    setApprovals(clean.approvals);
    setGroupDetails(clean.groupDetails);
    setReleases(clean.releases);
    setPlaceholderServerUrl(clean.placeholderServerUrl);
    window.localStorage.removeItem(STORAGE_KEY);
    setRoute('home');
    setRouteParams({});
    showToast('Workspace data cleared');
  };

  return (
    <AppStateContext.Provider
      value={{
        route,
        routeParams,
        navigate,
        darkMode,
        toggleDarkMode,
        hasWorkspace,
        users,
        usersById,
        currentUser,
        initializeWorkspace,
        addMember,
        updateMember,
        removeMember,
        switchDemoUser,
        signInByEmail,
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
        deleteTask,
        addSubtask,
        toggleSubtask,
        deleteSubtask,
        addAttachment,
        deleteAttachment,
        addComment,
        recordReviewDecision,
        createList,
        updateList,
        deleteList,
        createListFromTemplate,
        createProject,
        updateProject,
        deleteProject,
        approvals,
        submitApprovalRequest,
        resolveApproval,
        updateMemberRoleAndRank,
        addCategory,
        deleteCategory,
        groupDetails,
        updateGroupDetails,
        releases,
        addRelease,
        placeholderServerUrl,
        setPlaceholderServerUrl,
        updateCurrentUserProfile,
        exportWorkspaceJson,
        importWorkspaceJson,
        resetDemoState,
        isNewTaskModalOpen,
        setNewTaskModalOpen,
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
