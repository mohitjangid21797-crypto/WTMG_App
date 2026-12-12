import '../../demo/demo_notifications.dart';
import '../../models/app_notification.dart';
import '../notification_repository.dart';

class DemoNotificationRepository implements NotificationRepository {
  final List<AppNotification> _notifications =
      List<AppNotification>.from(DemoNotifications.initialNotifications);
  NotificationPreferences _prefs = DemoNotifications.initialPreferences;

  @override
  Future<List<AppNotification>> fetchNotifications() async =>
      List<AppNotification>.from(_notifications);

  @override
  Future<NotificationPreferences> fetchPreferences() async => _prefs;

  @override
  Future<void> savePreferences(NotificationPreferences prefs) async {
    _prefs = prefs;
  }
}
