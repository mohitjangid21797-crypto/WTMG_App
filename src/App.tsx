import React from 'react';
import {
  BarChart3,
  Bell,
  Calendar,
  CheckSquare,
  FolderKanban,
  Home,
  ListTodo,
  Search,
  Settings,
  Shield,
  Users,
} from 'lucide-react';
import { AppRoute } from './data/models/types';
import { useAppState } from './state/AppStateContext';
import { DemoNoticeBanner } from './components/ui/Primitives';
import {
  HomeView,
  ListDetailView,
  ListsView,
  MyTasksView,
  NewTaskModal,
  ProjectDetailView,
  ProjectsView,
  RoleBanner,
  SearchView,
  TaskDetailView,
} from './components/WorkspaceViews';
import {
  AdminView,
  AuthDemoView,
  CalendarTimelineView,
  NotificationSettingsView,
  NotificationsView,
  ProfileView,
  ReportsView,
  SettingsView,
  TeamView,
} from './components/WorkspaceMoreViews';

const NAV_ITEMS: Array<{ route: AppRoute; label: string; icon: React.ReactNode }> = [
  { route: 'home', label: 'Home', icon: <Home className="w-4 h-4" /> },
  { route: 'my-tasks', label: 'My Tasks', icon: <CheckSquare className="w-4 h-4" /> },
  { route: 'lists', label: 'Lists', icon: <ListTodo className="w-4 h-4" /> },
  { route: 'projects', label: 'Projects', icon: <FolderKanban className="w-4 h-4" /> },
  { route: 'calendar', label: 'Calendar', icon: <Calendar className="w-4 h-4" /> },
  { route: 'team', label: 'Team', icon: <Users className="w-4 h-4" /> },
  { route: 'search', label: 'Search', icon: <Search className="w-4 h-4" /> },
  { route: 'reports', label: 'Reports', icon: <BarChart3 className="w-4 h-4" /> },
  { route: 'notifications', label: 'Alerts', icon: <Bell className="w-4 h-4" /> },
  { route: 'settings', label: 'Settings', icon: <Settings className="w-4 h-4" /> },
  { route: 'admin', label: 'Admin', icon: <Shield className="w-4 h-4" /> },
];

export default function App() {
  const { route, navigate, unreadNotificationCount, toastMessage } = useAppState();

  const renderPage = () => {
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

  return (
    <div className="min-h-screen flex flex-col md:flex-row bg-slate-50 dark:bg-slate-950 text-slate-900 dark:text-slate-100">
      <aside className="md:w-56 shrink-0 border-b md:border-b-0 md:border-r border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-3">
        <div className="flex items-center justify-between px-2 py-2 mb-2">
          <div>
            <div className="font-bold text-base tracking-tight">WTMG</div>
            <div className="text-[11px] text-slate-500">Demo data · Web Preview</div>
          </div>
          <span className="text-[10px] font-semibold px-2 py-0.5 rounded bg-slate-100 dark:bg-slate-800 text-slate-600 dark:text-slate-300">
            Demo
          </span>
        </div>
        <nav className="flex md:flex-col gap-1 overflow-x-auto pb-1 md:pb-0">
          {NAV_ITEMS.map((item) => {
            const active =
              route === item.route ||
              (item.route === 'my-tasks' && route === 'task-detail') ||
              (item.route === 'lists' && route === 'list-detail') ||
              (item.route === 'projects' && route === 'project-detail') ||
              (item.route === 'calendar' && route === 'timeline') ||
              (item.route === 'team' && route === 'profile') ||
              (item.route === 'notifications' && route === 'notification-settings');

            return (
              <button
                key={item.route}
                type="button"
                onClick={() => navigate(item.route)}
                className={`flex items-center justify-between gap-2 px-3 py-2 rounded-lg text-xs font-medium whitespace-nowrap transition-colors ${
                  active
                    ? 'bg-blue-600 text-white'
                    : 'text-slate-700 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-800'
                }`}
              >
                <span className="flex items-center gap-2">
                  {item.icon}
                  {item.label}
                </span>
                {item.route === 'notifications' && unreadNotificationCount > 0 && (
                  <span
                    className={`px-1.5 py-0.5 rounded-full text-[10px] font-bold ${
                      active
                        ? 'bg-white/20 text-white'
                        : 'bg-blue-100 text-blue-700 dark:bg-blue-900 dark:text-blue-200'
                    }`}
                  >
                    {unreadNotificationCount}
                  </span>
                )}
              </button>
            );
          })}
        </nav>
      </aside>

      <main className="flex-1 min-w-0 p-4 md:p-6 max-w-6xl mx-auto w-full space-y-5">
        <DemoNoticeBanner
          title="WTMG Web Preview"
          message="Port 3000 preview running. The complete Flutter & Dart Android codebase is located in lib/."
        />
        <RoleBanner />
        {renderPage()}
      </main>

      <NewTaskModal />

      {toastMessage && (
        <div className="fixed bottom-4 right-4 z-50 px-4 py-2.5 rounded-xl bg-slate-900 text-white text-xs font-medium shadow-lg">
          {toastMessage}
        </div>
      )}
    </div>
  );
}
