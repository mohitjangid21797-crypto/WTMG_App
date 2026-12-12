enum TaskCommentKind { comment, activity }

class TaskComment {
  const TaskComment({
    required this.id,
    required this.taskId,
    required this.authorId,
    required this.text,
    required this.createdAt,
    this.kind = TaskCommentKind.comment,
  });

  final String id;
  final String taskId;
  final String authorId;
  final String text;
  final DateTime createdAt;
  final TaskCommentKind kind;
}
