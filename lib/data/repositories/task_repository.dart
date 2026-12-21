import '../models/task.dart';
import '../models/task_comment.dart';

/// Repository interface for tasks, subtasks, reviews, and comments.
///
/// pending-change queue, push/pull sync, and WebSocket "poke" refresh.
abstract class TaskRepository {
  Future<List<Task>> fetchTasks();
  Future<List<TaskComment>> fetchComments();
  Future<void> saveTask(Task task);
  Future<void> addComment(TaskComment comment);
}
