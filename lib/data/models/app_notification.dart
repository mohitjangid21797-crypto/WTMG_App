enum DemoNotificationType {
  assignment('Assignment'),
  review('Review'),
  deadline('Deadline'),
  comment('Comment'),
  demoNotice('Demo Notice');

  const DemoNotificationType(this.label);
  final String label;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    required this.read,
    this.targetTaskId,
  });

  final String id;
  final String title;
  final String message;
  final DemoNotificationType type;
  final DateTime timestamp;
  final bool read;
  final String? targetTaskId;

  AppNotification copyWith({bool? read}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      type: type,
      timestamp: timestamp,
      read: read ?? this.read,
      targetTaskId: targetTaskId,
    );
  }
}

class NotificationPreferences {
  const NotificationPreferences({
    this.notifyAssignments = true,
    this.notifyReviews = true,
    this.notifyDeadlines = true,
    this.notifyComments = true,
    this.quietHoursEnabled = true,
    this.quietHoursStart = '22:00',
    this.quietHoursEnd = '07:30',
    this.dailySummaryTime = '08:30',
    this.lockScreenPrivacy = true,
  });

  final bool notifyAssignments;
  final bool notifyReviews;
  final bool notifyDeadlines;
  final bool notifyComments;
  final bool quietHoursEnabled;
  final String quietHoursStart;
  final String quietHoursEnd;
  final String dailySummaryTime;
  final bool lockScreenPrivacy;

  NotificationPreferences copyWith({
    bool? notifyAssignments,
    bool? notifyReviews,
    bool? notifyDeadlines,
    bool? notifyComments,
    bool? quietHoursEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    String? dailySummaryTime,
    bool? lockScreenPrivacy,
  }) {
    return NotificationPreferences(
      notifyAssignments: notifyAssignments ?? this.notifyAssignments,
      notifyReviews: notifyReviews ?? this.notifyReviews,
      notifyDeadlines: notifyDeadlines ?? this.notifyDeadlines,
      notifyComments: notifyComments ?? this.notifyComments,
      quietHoursEnabled: quietHoursEnabled ?? this.quietHoursEnabled,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      dailySummaryTime: dailySummaryTime ?? this.dailySummaryTime,
      lockScreenPrivacy: lockScreenPrivacy ?? this.lockScreenPrivacy,
    );
  }
}
