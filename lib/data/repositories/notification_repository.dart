import '../models/app_notification.dart';

/// Repository interface for notifications and alert preferences.
///
/// quiet-hours server preferences, and real notification inbox pagination.
abstract class NotificationRepository {
  Future<List<AppNotification>> fetchNotifications();
  Future<NotificationPreferences> fetchPreferences();
  Future<void> savePreferences(NotificationPreferences prefs);
}
