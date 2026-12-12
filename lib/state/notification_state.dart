import 'package:flutter/foundation.dart';
import '../data/demo/demo_notifications.dart';
import '../data/models/app_notification.dart';

class NotificationState extends ChangeNotifier {
  List<AppNotification> _notifications =
      List<AppNotification>.from(DemoNotifications.initialNotifications);
  NotificationPreferences _preferences = DemoNotifications.initialPreferences;

  List<AppNotification> get notifications =>
      List<AppNotification>.unmodifiable(_notifications);

  NotificationPreferences get preferences => _preferences;

  int get unreadCount => _notifications.where((n) => !n.read).length;

  void addNotification({
    required String title,
    required String message,
    required DemoNotificationType type,
    String? targetTaskId,
  }) {
    final next = AppNotification(
      id: 'ntf-${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      message: message,
      type: type,
      timestamp: DateTime.now(),
      read: false,
      targetTaskId: targetTaskId,
    );
    _notifications = [next, ..._notifications];
    notifyListeners();
  }

  void markRead(String id) {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(read: true) : n)
        .toList();
    notifyListeners();
  }

  void markAllRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(read: true)).toList();
    notifyListeners();
  }

  void updatePreferences(NotificationPreferences prefs) {
    _preferences = prefs;
    notifyListeners();
  }

  void reset() {
    _notifications =
        List<AppNotification>.from(DemoNotifications.initialNotifications);
    _preferences = DemoNotifications.initialPreferences;
    notifyListeners();
  }
}
