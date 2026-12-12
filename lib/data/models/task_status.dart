enum TaskStatus {
  todo('To Do'),
  inProgress('In Progress'),
  inReview('In Review'),
  done('Done'),
  blocked('Blocked');

  const TaskStatus(this.label);
  final String label;
}
