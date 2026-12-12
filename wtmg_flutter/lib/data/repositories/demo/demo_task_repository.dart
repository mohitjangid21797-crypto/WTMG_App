import '../../demo/demo_tasks.dart';
import '../../models/task.dart';
import '../../models/task_comment.dart';
import '../task_repository.dart';

class DemoTaskRepository implements TaskRepository {
  final List<Task> _tasks = List<Task>.from(DemoTasks.initialTasks);
  final List<TaskComment> _comments =
      List<TaskComment>.from(DemoTasks.initialComments);

  @override
  Future<List<Task>> fetchTasks() async => List<Task>.from(_tasks);

  @override
  Future<List<TaskComment>> fetchComments() async =>
      List<TaskComment>.from(_comments);

  @override
  Future<void> saveTask(Task task) async {
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      _tasks[index] = task;
    } else {
      _tasks.insert(0, task);
    }
  }

  @override
  Future<void> addComment(TaskComment comment) async {
    _comments.add(comment);
  }
}
