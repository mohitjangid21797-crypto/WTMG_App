import '../models/app_notification.dart';

class DemoNotifications {
  static final List<AppNotification> initialNotifications = [
    AppNotification(
      id: 'ntf-1',
      title: 'Review requested on Sub-basin 4 calibration',
      message:
          'Priya Kulkarni submitted NSE calibration results for review on task tsk-101.',
      type: DemoNotificationType.review,
      timestamp: DateTime(2026, 12, 12, 9, 10),
      read: false,
      targetTaskId: 'tsk-101',
    ),
    AppNotification(
      id: 'ntf-2',
      title: 'Overdue deadline reminder: DST Progress Report',
      message: 'Task tsk-102 was due 2026-12-09. Current progress is 60%.',
      type: DemoNotificationType.deadline,
      timestamp: DateTime(2026, 12, 12, 8, 0),
      read: false,
      targetTaskId: 'tsk-102',
    ),
    AppNotification(
      id: 'ntf-3',
      title: 'New comment on Restricted Task',
      message:
          'Dr. Arjun Deshmukh added a note on borehole salinity anonymization protocol.',
      type: DemoNotificationType.comment,
      timestamp: DateTime(2026, 12, 11, 11, 10),
      read: true,
      targetTaskId: 'tsk-104',
    ),
    AppNotification(
      id: 'ntf-4',
      title: 'Task assigned: Journal Club Moderation',
      message: 'Rohan and Ananya were assigned to Friday Hydrology Journal Club.',
      type: DemoNotificationType.assignment,
      timestamp: DateTime(2026, 12, 11, 10, 15),
      read: true,
      targetTaskId: 'tsk-108',
    ),
    AppNotification(
      id: 'ntf-5',
      title: 'Local Demo Notification Inbox',
      message:
          'Notifications in this frontend phase are local demo records only and do not trigger Android push alerts.',
      type: DemoNotificationType.demoNotice,
      timestamp: DateTime(2026, 12, 10, 9, 0),
      read: true,
    ),
  ];

  static const NotificationPreferences initialPreferences = NotificationPreferences();
}
