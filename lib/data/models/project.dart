enum ProjectMemberRole {
  manager('Manager'),
  member('Member'),
  viewer('Viewer');

  const ProjectMemberRole(this.label);
  final String label;
}

class ProjectMemberAssignment {
  const ProjectMemberAssignment({
    required this.userId,
    required this.role,
  });

  final String userId;
  final ProjectMemberRole role;
}

class Project {
  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.ownerId,
    required this.startDate,
    required this.dueDate,
    required this.progress,
    required this.visibleToWholeGroup,
    required this.visibilityLabel,
    required this.members,
  });

  final String id;
  final String name;
  final String description;
  final String ownerId;
  final DateTime startDate;
  final DateTime dueDate;
  final int progress;
  final bool visibleToWholeGroup;
  final String visibilityLabel;
  final List<ProjectMemberAssignment> members;

  Project copyWith({
    String? name,
    String? description,
    DateTime? startDate,
    DateTime? dueDate,
    int? progress,
    bool? visibleToWholeGroup,
    String? visibilityLabel,
    List<ProjectMemberAssignment>? members,
  }) {
    return Project(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      ownerId: ownerId,
      startDate: startDate ?? this.startDate,
      dueDate: dueDate ?? this.dueDate,
      progress: progress ?? this.progress,
      visibleToWholeGroup: visibleToWholeGroup ?? this.visibleToWholeGroup,
      visibilityLabel: visibilityLabel ?? this.visibilityLabel,
      members: members ?? this.members,
    );
  }
}
