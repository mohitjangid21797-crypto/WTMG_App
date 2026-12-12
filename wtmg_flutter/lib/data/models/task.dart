import 'task_priority.dart';
import 'task_status.dart';

enum ReviewDecision {
  pending('Awaiting Review'),
  approved('Approved'),
  changesRequested('Changes Requested'),
  rejected('Rejected');

  const ReviewDecision(this.label);
  final String label;
}

class SubtaskItem {
  const SubtaskItem({
    required this.id,
    required this.title,
    required this.completed,
  });

  final String id;
  final String title;
  final bool completed;

  SubtaskItem copyWith({
    String? title,
    bool? completed,
  }) {
    return SubtaskItem(
      id: id,
      title: title ?? this.title,
      completed: completed ?? this.completed,
    );
  }
}

class DemoAttachment {
  const DemoAttachment({
    required this.id,
    required this.fileName,
    required this.fileSizeLabel,
    required this.uploadedById,
    required this.uploadedAtLabel,
  });

  final String id;
  final String fileName;
  final String fileSizeLabel;
  final String uploadedById;
  final String uploadedAtLabel;
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.listId,
    this.projectId,
    required this.ownerId,
    required this.status,
    required this.priority,
    required this.categoryId,
    required this.startDate,
    required this.dueDate,
    required this.dueTimeLabel,
    required this.assigneeIds,
    this.collaboratorIds = const [],
    this.reviewerIds = const [],
    this.watcherIds = const [],
    this.subtaskIds = const [],
    this.subtasks = const [],
    this.dependencyIds = const [],
    this.restricted = false,
    this.progress = 0,
    this.reviewDecision = ReviewDecision.pending,
    this.reviewNotes,
    this.attachments = const [],
  });

  final String id;
  final String title;
  final String description;
  final String listId;
  final String? projectId;
  final String ownerId;
  final TaskStatus status;
  final TaskPriority priority;
  final String categoryId;
  final DateTime startDate;
  final DateTime dueDate;
  final String dueTimeLabel;
  final List<String> assigneeIds;
  final List<String> collaboratorIds;
  final List<String> reviewerIds;
  final List<String> watcherIds;
  final List<String> subtaskIds;
  final List<SubtaskItem> subtasks;
  final List<String> dependencyIds;
  final bool restricted;
  final int progress;
  final ReviewDecision reviewDecision;
  final String? reviewNotes;
  final List<DemoAttachment> attachments;

  bool isOverdue(DateTime referenceToday) {
    if (status == TaskStatus.done) return false;
    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final refDay = DateTime(referenceToday.year, referenceToday.month, referenceToday.day);
    return dueDay.isBefore(refDay);
  }

  bool isDueToday(DateTime referenceToday) {
    return dueDate.year == referenceToday.year &&
        dueDate.month == referenceToday.month &&
        dueDate.day == referenceToday.day;
  }

  Task copyWith({
    String? title,
    String? description,
    String? listId,
    String? projectId,
    bool clearProjectId = false,
    TaskStatus? status,
    TaskPriority? priority,
    String? categoryId,
    DateTime? startDate,
    DateTime? dueDate,
    String? dueTimeLabel,
    List<String>? assigneeIds,
    List<String>? collaboratorIds,
    List<String>? reviewerIds,
    List<String>? watcherIds,
    List<String>? subtaskIds,
    List<SubtaskItem>? subtasks,
    List<String>? dependencyIds,
    bool? restricted,
    int? progress,
    ReviewDecision? reviewDecision,
    String? reviewNotes,
    List<DemoAttachment>? attachments,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      listId: listId ?? this.listId,
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      ownerId: ownerId,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      categoryId: categoryId ?? this.categoryId,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      dueTimeLabel: dueTimeLabel ?? this.dueTimeLabel,
      assigneeIds: assigneeIds ?? this.assigneeIds,
      collaboratorIds: collaboratorIds ?? this.collaboratorIds,
      reviewerIds: reviewerIds ?? this.reviewerIds,
      watcherIds: watcherIds ?? this.watcherIds,
      subtaskIds: subtaskIds ?? this.subtaskIds,
      subtasks: subtasks ?? this.subtasks,
      dependencyIds: dependencyIds ?? this.dependencyIds,
      restricted: restricted ?? this.restricted,
      progress: progress ?? this.progress,
      reviewDecision: reviewDecision ?? this.reviewDecision,
      reviewNotes: reviewNotes ?? this.reviewNotes,
      attachments: attachments ?? this.attachments,
    );
  }
}
