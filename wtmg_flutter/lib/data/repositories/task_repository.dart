import '../models/task.dart';
import '../models/task_comment.dart';

/// Repository interface for tasks, subtasks, reviews, and comments.
///
/// TODO(integration): Back with WTMG server API, offline SQLite cache,
/// pending-change queue, push/pull sync, and WebSocket "poke" refresh.
/// TODO(integration): Support private file uploads and expiring download links.
abstract class TaskRepository {
  Future<List<Task>> fetchTasks();
  Future<List<TaskComment>> fetchComments();
  Future<void> saveTask(Task task);
  Future<void> addComment(TaskComment comment);
}
