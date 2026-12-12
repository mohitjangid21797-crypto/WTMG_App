import {
  AppNotification,
  AppUser,
  Category,
  ListTemplate,
  NotificationPreferences,
  Project,
  Task,
  TaskComment,
  WorkList,
} from '../models/types';

/**
 * Repository interfaces decoupling UI and state from future backend services.
 *
 * TODO(integration): Replace demo implementations with API-backed repositories:
 * - Authentication and bearer-token storage
 * - Server REST/GraphQL API requests to WTMG backend
 * - Offline database cache and pending-change mutation queue
 * - Push and pull synchronization + WebSocket "poke" invalidation
 * - Firebase Cloud Messaging / push notification registration
 * - Private file uploads and expiring signed download links
 * - Personal and group backup export/restore endpoints
 * - Server-enforced permissions and visibility filtering
 */

export interface IUserRepository {
  getUsers(): AppUser[];
  getUserById(id: string): AppUser | undefined;
}

export interface ITaskRepository {
  getTasks(): Task[];
  getComments(): TaskComment[];
}

export interface IListRepository {
  getLists(): WorkList[];
  getCategories(): Category[];
  getTemplates(): ListTemplate[];
}

export interface IProjectRepository {
  getProjects(): Project[];
}

export interface INotificationRepository {
  getNotifications(): AppNotification[];
  getPreferences(): NotificationPreferences;
}
