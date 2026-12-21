import 'package:flutter/foundation.dart';
import '../data/demo/demo_tasks.dart';
import '../data/models/task.dart';
import '../data/models/task_comment.dart';
import '../data/models/task_priority.dart';
import '../data/models/task_status.dart';

class TaskState extends ChangeNotifier {
  List<Task> _tasks = List<Task>.from(DemoTasks.initialTasks);
  List<TaskComment> _comments = List<TaskComment>.from(DemoTasks.initialComments);

  List<Task> get allTasks => List<Task>.unmodifiable(_tasks);
  List<TaskComment> get allComments => List<TaskComment>.unmodifiable(_comments);

  Map<String, Task> get tasksById => {
        for (final t in _tasks) t.id: t,
      };

  List<TaskComment> commentsForTask(String taskId) {
    return _comments.where((c) => c.taskId == taskId).toList();
  }

  List<TaskComment> get recentActivity =>
      List<TaskComment>.unmodifiable(_comments.reversed.take(8).toList());

  Task? taskById(String id) => tasksById[id];

  void addTask(Task task, {required String actorId}) {
    _tasks = [task, ..._tasks];
    _comments = [
      ..._comments,
      TaskComment(
        id: 'cmt-${DateTime.now().millisecondsSinceEpoch}',
        taskId: task.id,
        authorId: actorId,
        text: 'Created task.',
        createdAt: DateTime.now(),
        kind: TaskCommentKind.activity,
      ),
    ];
    notifyListeners();
  }

  void updateTask(Task updated) {
    _tasks = _tasks.map((t) => t.id == updated.id ? updated : t).toList();
    notifyListeners();
  }

  void deleteTask(String taskId) {
    _tasks = _tasks
        .where((t) => t.id != taskId)
        .map((t) => t.copyWith(
              dependencyIds: t.dependencyIds.where((d) => d != taskId).toList(),
            ))
        .toList();
    _comments = _comments.where((c) => c.taskId != taskId).toList();
    notifyListeners();
  }

  void deleteTasksForList(String listId) {
    final ids = _tasks.where((t) => t.listId == listId).map((t) => t.id).toSet();
    _tasks = _tasks.where((t) => t.listId != listId).toList();
    _comments = _comments.where((c) => !ids.contains(c.taskId)).toList();
    notifyListeners();
  }

  void clearProjectFromTasks(String projectId) {
    _tasks = _tasks
        .map((t) => t.projectId == projectId ? t.copyWith(clearProjectId: true) : t)
        .toList();
    notifyListeners();
  }

  void updateTaskStatus(String taskId, TaskStatus status, {String? actorId}) {
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      return t.copyWith(
        status: status,
        progress: status == TaskStatus.done ? 100 : t.progress,
      );
    }).toList();

    if (actorId != null) {
      _comments = [
        ..._comments,
        TaskComment(
          id: 'cmt-${DateTime.now().millisecondsSinceEpoch}',
          taskId: taskId,
          authorId: actorId,
          text: 'Updated status to ${status.label}.',
          createdAt: DateTime.now(),
          kind: TaskCommentKind.activity,
        ),
      ];
    }
    notifyListeners();
  }

  void addSubtask(String taskId, String title) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      final nextSubtasks = [
        ...t.subtasks,
        SubtaskItem(
          id: 'sub-${DateTime.now().millisecondsSinceEpoch}',
          title: trimmed,
          completed: false,
        ),
      ];
      final doneCount = nextSubtasks.where((s) => s.completed).length;
      final nextProgress = ((doneCount / nextSubtasks.length) * 100).round();
      return t.copyWith(
        subtasks: nextSubtasks,
        subtaskIds: nextSubtasks.map((s) => s.id).toList(),
        progress: nextProgress,
      );
    }).toList();
    notifyListeners();
  }

  void toggleSubtask(String taskId, String subtaskId) {
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      final nextSubtasks = t.subtasks
          .map((s) =>
              s.id == subtaskId ? s.copyWith(completed: !s.completed) : s)
          .toList();
      final doneCount = nextSubtasks.where((s) => s.completed).length;
      final nextProgress = nextSubtasks.isEmpty
          ? t.progress
          : ((doneCount / nextSubtasks.length) * 100).round();
      return t.copyWith(subtasks: nextSubtasks, progress: nextProgress);
    }).toList();
    notifyListeners();
  }

  void deleteSubtask(String taskId, String subtaskId) {
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      final nextSubtasks = t.subtasks.where((s) => s.id != subtaskId).toList();
      final doneCount = nextSubtasks.where((s) => s.completed).length;
      final nextProgress = nextSubtasks.isEmpty
          ? t.progress
          : ((doneCount / nextSubtasks.length) * 100).round();
      return t.copyWith(
        subtasks: nextSubtasks,
        subtaskIds: nextSubtasks.map((s) => s.id).toList(),
        progress: nextProgress,
      );
    }).toList();
    notifyListeners();
  }

  void addAttachment(
    String taskId, {
    required String fileName,
    required String fileSizeLabel,
    required String uploadedById,
  }) {
    final trimmed = fileName.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    final uploadedLabel =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} '
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      return t.copyWith(
        attachments: [
          ...t.attachments,
          DemoAttachment(
            id: 'att-${now.millisecondsSinceEpoch}',
            fileName: trimmed,
            fileSizeLabel:
                fileSizeLabel.trim().isEmpty ? 'Attached file' : fileSizeLabel.trim(),
            uploadedById: uploadedById,
            uploadedAtLabel: uploadedLabel,
          ),
        ],
      );
    }).toList();
    notifyListeners();
  }

  void deleteAttachment(String taskId, String attachmentId) {
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      return t.copyWith(
        attachments: t.attachments.where((a) => a.id != attachmentId).toList(),
      );
    }).toList();
    notifyListeners();
  }

  void addComment(String taskId, String authorId, String text) {
    if (text.trim().isEmpty) return;
    _comments = [
      ..._comments,
      TaskComment(
        id: 'cmt-${DateTime.now().millisecondsSinceEpoch}',
        taskId: taskId,
        authorId: authorId,
        text: text.trim(),
        createdAt: DateTime.now(),
        kind: TaskCommentKind.comment,
      ),
    ];
    notifyListeners();
  }

  void recordReviewDecision(
    String taskId, {
    required String reviewerId,
    required ReviewDecision decision,
    required String notes,
  }) {
    _tasks = _tasks.map((t) {
      if (t.id != taskId) return t;
      final nextStatus = decision == ReviewDecision.approved
          ? TaskStatus.done
          : decision == ReviewDecision.changesRequested
              ? TaskStatus.inProgress
              : t.status;
      return t.copyWith(
        reviewDecision: decision,
        reviewNotes: notes.trim().isEmpty ? null : notes.trim(),
        status: nextStatus,
        progress: decision == ReviewDecision.approved ? 100 : t.progress,
      );
    }).toList();
    _comments = [
      ..._comments,
      TaskComment(
        id: 'cmt-${DateTime.now().millisecondsSinceEpoch}',
        taskId: taskId,
        authorId: reviewerId,
        text:
            'Recorded review decision: ${decision.label}${notes.trim().isNotEmpty ? ' — "${notes.trim()}"' : ''}',
        createdAt: DateTime.now(),
        kind: TaskCommentKind.activity,
      ),
    ];
    notifyListeners();
  }

  Task createNewTask({
    required String title,
    required String description,
    required String listId,
    String? projectId,
    required String ownerId,
    required TaskPriority priority,
    required String categoryId,
    required DateTime startDate,
    required DateTime dueDate,
    required String dueTimeLabel,
    required List<String> assigneeIds,
    required List<String> collaboratorIds,
    required List<String> reviewerIds,
    required List<String> watcherIds,
    required bool restricted,
    List<String> dependencyIds = const [],
  }) {
    final task = Task(
      id: 'tsk-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      listId: listId,
      projectId: projectId,
      ownerId: ownerId,
      status: TaskStatus.todo,
      priority: priority,
      categoryId: categoryId,
      startDate: startDate,
      dueDate: dueDate,
      dueTimeLabel: dueTimeLabel,
      assigneeIds: assigneeIds.isEmpty ? [ownerId] : assigneeIds,
      collaboratorIds: collaboratorIds,
      reviewerIds: reviewerIds,
      watcherIds: watcherIds,
      dependencyIds: dependencyIds,
      restricted: restricted,
    );
    addTask(task, actorId: ownerId);
    return task;
  }

  void replaceState({
    required List<Task> tasks,
    required List<TaskComment> comments,
  }) {
    _tasks = tasks;
    _comments = comments;
    notifyListeners();
  }

  void reset() {
    _tasks = List<Task>.from(DemoTasks.initialTasks);
    _comments = List<TaskComment>.from(DemoTasks.initialComments);
    notifyListeners();
  }
}
