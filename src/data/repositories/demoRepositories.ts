import {
  DEMO_CATEGORIES,
  DEMO_COMMENTS,
  DEMO_LISTS,
  DEMO_NOTIFICATIONS,
  DEMO_NOTIFICATION_PREFS,
  DEMO_PROJECTS,
  DEMO_TASKS,
  DEMO_TEMPLATES,
  DEMO_USERS,
} from '../demo/demoData';
import {
  IListRepository,
  INotificationRepository,
  IProjectRepository,
  ITaskRepository,
  IUserRepository,
} from './interfaces';

// TODO(integration): Swap these local demo implementations for HTTP + offline-cached repositories.

export class DemoUserRepository implements IUserRepository {
  getUsers() {
    return structuredClone(DEMO_USERS);
  }
  getUserById(id: string) {
    const user = DEMO_USERS.find((u) => u.id === id);
    return user ? structuredClone(user) : undefined;
  }
}

export class DemoTaskRepository implements ITaskRepository {
  getTasks() {
    return structuredClone(DEMO_TASKS);
  }
  getComments() {
    return structuredClone(DEMO_COMMENTS);
  }
}

export class DemoListRepository implements IListRepository {
  getLists() {
    return structuredClone(DEMO_LISTS);
  }
  getCategories() {
    return structuredClone(DEMO_CATEGORIES);
  }
  getTemplates() {
    return structuredClone(DEMO_TEMPLATES);
  }
}

export class DemoProjectRepository implements IProjectRepository {
  getProjects() {
    return structuredClone(DEMO_PROJECTS);
  }
}

export class DemoNotificationRepository implements INotificationRepository {
  getNotifications() {
    return structuredClone(DEMO_NOTIFICATIONS);
  }
  getPreferences() {
    return structuredClone(DEMO_NOTIFICATION_PREFS);
  }
}

export const demoRepositories = {
  users: new DemoUserRepository(),
  tasks: new DemoTaskRepository(),
  lists: new DemoListRepository(),
  projects: new DemoProjectRepository(),
  notifications: new DemoNotificationRepository(),
};
