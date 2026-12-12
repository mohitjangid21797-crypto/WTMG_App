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
        text: 'Created task in local demo workspace.',
        createdAt: DateTime(2026, 12, 12, 10, 0),
        kind: TaskCommentKind.activity,
      ),
    ];
    notifyListeners();
  }

  void updateTask(Task updated) {
    _tasks = _tasks.map((t) => t.id == updated.id ? updated : t).toList();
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
          text: 'Updated status to ${status.label} (local demo).',
          createdAt: DateTime(2026, 12, 12, 10, 15),
          kind: TaskCommentKind.activity,
        ),
      ];
    }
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

  void addComment(String taskId, String authorId, String text) {
    if (text.trim().isEmpty) return;
    _comments = [
      ..._comments,
      TaskComment(
        id: 'cmt-${DateTime.now().millisecondsSinceEpoch}',
        taskId: taskId,
        authorId: authorId,
        text: text.trim(),
        createdAt: DateTime(2026, 12, 12, 10, 30),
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
        createdAt: DateTime(2026, 12, 12, 10, 45),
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
  }) {
    final task = Task(
      id: 'tsk-${DateTime.now().millisecondsSinceEpoch % 10000}',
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
      restricted: restricted,
    );
    addTask(task, actorId: ownerId);
    return task;
  }

  void reset() {
    _tasks = List<Task>.from(DemoTasks.initialTasks);
    _comments = List<TaskComment>.from(DemoTasks.initialComments);
    notifyListeners();
  }
}
