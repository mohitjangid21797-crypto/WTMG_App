enum WorkListType {
  personal('Personal'),
  work('Work');

  const WorkListType(this.label);
  final String label;
}

class WorkList {
  const WorkList({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.ownerId,
    required this.categoryId,
    this.projectId,
    required this.visibilityLabel,
    this.sharedWithUserIds = const [],
    this.seniorVisibilityEnabled = false,
  });

  final String id;
  final String name;
  final String description;
  final WorkListType type;
  final String ownerId;
  final String categoryId;
  final String? projectId;
  final String visibilityLabel;
  final List<String> sharedWithUserIds;
  final bool seniorVisibilityEnabled;

  WorkList copyWith({
    String? name,
    String? description,
    WorkListType? type,
    String? categoryId,
    String? projectId,
    String? visibilityLabel,
    List<String>? sharedWithUserIds,
    bool? seniorVisibilityEnabled,
  }) {
    return WorkList(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type ?? this.type,
      ownerId: ownerId,
      categoryId: categoryId ?? this.categoryId,
      projectId: projectId ?? this.projectId,
      visibilityLabel: visibilityLabel ?? this.visibilityLabel,
      sharedWithUserIds: sharedWithUserIds ?? this.sharedWithUserIds,
      seniorVisibilityEnabled: seniorVisibilityEnabled ?? this.seniorVisibilityEnabled,
    );
  }
}

class ListTemplate {
  const ListTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.defaultType,
    required this.categoryId,
    required this.sampleTaskTitles,
  });

  final String id;
  final String name;
  final String description;
  final WorkListType defaultType;
  final String categoryId;
  final List<String> sampleTaskTitles;
}
