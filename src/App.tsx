import { useState } from 'react';
import {
  ArrowLeft,
  Bell,
  CheckCircle2,
  FolderKanban,
  Home,
  LayoutGrid,
  ListTodo,
  Monitor,
  Plus,
  Search,
  Smartphone,
} from 'lucide-react';
import { AppRoute } from './data/models/types';
import { useAppState } from './state/AppStateContext';
import {
  HomeView,
  ListDetailView,
  ListsView,
  MyTasksView,
  NewTaskModal,
  ProjectDetailView,
  ProjectsView,
  SearchView,
  TaskDetailView,
} from './components/WorkspaceViews';
import {
  AdminView,
  AuthDemoView,
  CalendarTimelineView,
  MoreHubView,
  NotificationSettingsView,
  NotificationsView,
  ProfileView,
  ReportsView,
  SettingsView,
  TeamView,
} from './components/WorkspaceMoreViews';
import { WorkspaceSetupView } from './components/WorkspaceSetupView';

const PAGE_TITLES: Record<AppRoute, string> = {
  home: 'WTMG',
  'my-tasks': 'My Tasks',
  'task-detail': 'Task Details',
  lists: 'Lists',
  'list-detail': 'List Details',
  projects: 'Projects',
  'project-detail': 'Project Details',
  calendar: 'Calendar',
  timeline: 'Timeline',
  team: 'Research Team',
  profile: 'Member Profile',
  search: 'Search',
  reports: 'Reports',
  notifications: 'Notifications',
  'notification-settings': 'Notification Prefs',
  settings: 'Settings',
  admin: 'Group Admin',
  'auth-demo': 'Account & Access',
};

const TOP_LEVEL_TABS: AppRoute[] = ['home', 'my-tasks', 'lists', 'projects'];

export default function App() {
  const {
    hasWorkspace,
    route,
    navigate,
    unreadNotificationCount,
    setNewTaskModalOpen,
    toastMessage,
  } = useAppState();
  const [moreHubActive, setMoreHubActive] = useState(false);
  const [wideMode, setWideMode] = useState(false);

  const isTopTab = TOP_LEVEL_TABS.includes(route) && !moreHubActive;

  const activeBottomTab: 'home' | 'my-tasks' | 'lists' | 'projects' | 'more' =
    moreHubActive || !TOP_LEVEL_TABS.includes(route)
      ? 'more'
      : (route as 'home' | 'my-tasks' | 'lists' | 'projects');

  const handleBottomTab = (tab: 'home' | 'my-tasks' | 'lists' | 'projects' | 'more') => {
    if (tab === 'more') {
      setMoreHubActive(true);
      return;
    }
    setMoreHubActive(false);
    navigate(tab);
  };

  const renderPage = () => {
    if (!hasWorkspace) return <WorkspaceSetupView />;
    if (moreHubActive) return <MoreHubView onSelect={() => setMoreHubActive(false)} />;

    switch (route) {
      case 'home':
        return <HomeView />;
      case 'my-tasks':
        return <MyTasksView />;
      case 'task-detail':
        return <TaskDetailView />;
      case 'lists':
        return <ListsView />;
      case 'list-detail':
        return <ListDetailView />;
      case 'projects':
        return <ProjectsView />;
      case 'project-detail':
        return <ProjectDetailView />;
      case 'calendar':
        return <CalendarTimelineView mode="calendar" />;
      case 'timeline':
        return <CalendarTimelineView mode="timeline" />;
      case 'team':
        return <TeamView />;
      case 'profile':
        return <ProfileView />;
      case 'search':
        return <SearchView />;
      case 'reports':
        return <ReportsView />;
      case 'notifications':
        return <NotificationsView />;
      case 'notification-settings':
        return <NotificationSettingsView />;
      case 'settings':
        return <SettingsView />;
      case 'admin':
        return <AdminView />;
      case 'auth-demo':
        return <AuthDemoView />;
    }
  };

  const showFab =
    hasWorkspace &&
    !moreHubActive &&
    (route === 'home' || route === 'my-tasks' || route === 'list-detail');

  return (
    <div className="min-h-screen bg-slate-100 dark:bg-slate-950 text-slate-900 dark:text-slate-100 flex flex-col items-center">
      {/* Viewport toggle strip on desktop */}
      <div className="hidden sm:flex w-full max-w-5xl items-center justify-between px-4 py-2 text-xs text-slate-500">
        <span>WTMG — Academic Research Work & Task Management</span>
        <button
          type="button"
          onClick={() => setWideMode((v) => !v)}
          className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-lg border border-slate-300 dark:border-slate-700 bg-white dark:bg-slate-900 text-slate-700 dark:text-slate-200 font-medium"
        >
          {wideMode ? <Smartphone className="w-3.5 h-3.5" /> : <Monitor className="w-3.5 h-3.5" />}
          {wideMode ? 'Mobile Phone Frame' : 'Expand Width'}
        </button>
      </div>

      {/* App Shell Container */}
      <div
        className={`relative w-full flex-1 flex flex-col bg-slate-50 dark:bg-slate-950 ${
          wideMode
            ? 'max-w-4xl sm:border-x sm:border-slate-200 dark:sm:border-slate-800'
            : 'sm:max-w-[430px] sm:my-2 sm:rounded-[28px] sm:border sm:border-slate-300 dark:sm:border-slate-800 sm:shadow-xl overflow-hidden'
        }`}
      >
        {/* Material 3 Sticky Top AppBar */}
        <header className="sticky top-0 z-30 h-14 px-3 bg-white/95 dark:bg-slate-900/95 backdrop-blur border-b border-slate-200 dark:border-slate-800 flex items-center justify-between gap-2">
          <div className="flex items-center gap-2 min-w-0">
            {hasWorkspace && !isTopTab && !moreHubActive && (
              <button
                type="button"
                aria-label="Back"
                onClick={() => {
                  if (route === 'task-detail') navigate('my-tasks');
                  else if (route === 'list-detail') navigate('lists');
                  else if (route === 'project-detail') navigate('projects');
                  else if (route === 'profile') navigate('team');
                  else if (route === 'timeline') navigate('calendar');
                  else if (route === 'notification-settings') navigate('notifications');
                  else setMoreHubActive(true);
                }}
                className="p-1.5 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-800"
              >
                <ArrowLeft className="w-5 h-5" />
              </button>
            )}
            <h1 className="text-base font-bold tracking-tight truncate">
              {!hasWorkspace
                ? 'WTMG Setup'
                : moreHubActive
                  ? 'Workspace'
                  : PAGE_TITLES[route]}
            </h1>
          </div>

          {hasWorkspace && (
            <div className="flex items-center gap-1 shrink-0">
              <button
                type="button"
                aria-label="Search"
                onClick={() => {
                  setMoreHubActive(false);
                  navigate('search');
                }}
                className="p-2 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-800"
              >
                <Search className="w-4 h-4" />
              </button>
              <button
                type="button"
                aria-label="Notifications"
                onClick={() => {
                  setMoreHubActive(false);
                  navigate('notifications');
                }}
                className="relative p-2 rounded-xl hover:bg-slate-100 dark:hover:bg-slate-800"
              >
                <Bell className="w-4 h-4" />
                {unreadNotificationCount > 0 && (
                  <span className="absolute top-1 right-1 w-4 h-4 rounded-full bg-red-600 text-white text-[10px] font-bold flex items-center justify-center">
                    {unreadNotificationCount}
                  </span>
                )}
              </button>
            </div>
          )}
        </header>

        {/* Scrollable Body */}
        <main className="flex-1 overflow-y-auto p-4">{renderPage()}</main>

        {/* Floating Action Button */}
        {showFab && (
          <button
            type="button"
            onClick={() => setNewTaskModalOpen(true)}
            className="absolute right-4 bottom-20 z-20 inline-flex items-center gap-1.5 px-4 py-3 rounded-2xl bg-blue-600 hover:bg-blue-700 text-white text-xs font-bold shadow-lg"
          >
            <Plus className="w-4 h-4" /> New Task
          </button>
        )}

        {/* Material 3 Bottom Navigation Bar */}
        {hasWorkspace && (
          <nav className="sticky bottom-0 z-30 h-16 px-2 bg-white dark:bg-slate-900 border-t border-slate-200 dark:border-slate-800 grid grid-cols-5 items-center">
            {(
              [
                ['home', 'Home', Home],
                ['my-tasks', 'Tasks', CheckCircle2],
                ['lists', 'Lists', ListTodo],
                ['projects', 'Projects', FolderKanban],
                ['more', 'More', LayoutGrid],
              ] as const
            ).map(([tab, label, Icon]) => {
              const active = activeBottomTab === tab;
              return (
                <button
                  key={tab}
                  type="button"
                  onClick={() => handleBottomTab(tab)}
                  className="flex flex-col items-center justify-center gap-1 py-1"
                >
                  <span
                    className={`relative px-3 py-1 rounded-full transition-colors ${
                      active
                        ? 'bg-blue-100 dark:bg-blue-950 text-blue-700 dark:text-blue-300'
                        : 'text-slate-500 dark:text-slate-400'
                    }`}
                  >
                    <Icon className="w-4 h-4" />
                    {tab === 'more' && unreadNotificationCount > 0 && (
                      <span className="absolute -top-0.5 right-1 w-2 h-2 rounded-full bg-red-600" />
                    )}
                  </span>
                  <span
                    className={`text-[10px] font-semibold ${
                      active ? 'text-blue-700 dark:text-blue-300' : 'text-slate-500 dark:text-slate-400'
                    }`}
                  >
                    {label}
                  </span>
                </button>
              );
            })}
          </nav>
        )}
      </div>

      {hasWorkspace && <NewTaskModal />}

      {toastMessage && (
        <div className="fixed bottom-20 left-1/2 -translate-x-1/2 z-50 px-4 py-2 rounded-xl bg-slate-900 text-white text-xs font-medium shadow-lg whitespace-nowrap">
          {toastMessage}
        </div>
      )}
    </div>
  );
}
