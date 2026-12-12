import 'package:flutter/material.dart';
import '../data/demo/demo_data.dart';
import '../data/models/project.dart';
import '../data/models/task.dart';
import '../data/models/task_priority.dart';
import '../data/models/work_list.dart';
import 'demo_user_state.dart';
import 'list_state.dart';
import 'notification_state.dart';
import 'task_state.dart';

class AppState extends ChangeNotifier {
  AppState() {
    userState.addListener(_relay);
    taskState.addListener(_relay);
    listState.addListener(_relay);
    notificationState.addListener(_relay);
  }

  final DemoUserState userState = DemoUserState();
  final TaskState taskState = TaskState();
  final ListState listState = ListState();
  final NotificationState notificationState = NotificationState();

  ThemeMode _themeMode = ThemeMode.light;
  String _placeholderServerUrl = 'https://wtmg-group.example.edu';

  ThemeMode get themeMode => _themeMode;
  String get placeholderServerUrl => _placeholderServerUrl;

  void _relay() => notifyListeners();

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setPlaceholderServerUrl(String url) {
    _placeholderServerUrl = url;
    notifyListeners();
  }

  List<Project> get visibleProjects {
    final viewer = userState.currentUser;
    return listState.allProjects
        .where((p) => DemoData.canViewProject(p, viewer))
        .toList();
  }

  List<WorkList> get visibleLists {
    final viewer = userState.currentUser;
    return listState.allLists
        .where(
          (l) => DemoData.canViewList(
            l,
            viewer,
            userState.usersById,
            listState.projectsById,
          ),
        )
        .toList();
  }

  List<Task> get visibleTasks {
    final viewer = userState.currentUser;
    return taskState.allTasks
        .where(
          (t) => DemoData.canViewTask(
            t,
            viewer,
            listState.listsById,
            userState.usersById,
            listState.projectsById,
          ),
        )
        .toList();
  }

  WorkList createListFromTemplate(ListTemplate template, {String? customName}) {
    final owner = userState.currentUser;
    final listId = 'lst-${DateTime.now().millisecondsSinceEpoch % 10000}';
    final created = WorkList(
      id: listId,
      name: (customName == null || customName.trim().isEmpty)
          ? '${template.name} (Demo)'
          : customName.trim(),
      description: template.description,
      type: template.defaultType,
      ownerId: owner.id,
      categoryId: template.categoryId,
      visibilityLabel: template.defaultType == WorkListType.personal
          ? 'Personal list · Private to owner'
          : 'Work list · Senior & team visibility',
      seniorVisibilityEnabled: template.defaultType == WorkListType.work,
    );
    listState.addList(created);
    for (var i = 0; i < template.sampleTaskTitles.length; i++) {
      taskState.createNewTask(
        title: template.sampleTaskTitles[i],
        description: 'Seeded from template "${template.name}" (Demo data).',
        listId: created.id,
        ownerId: owner.id,
        priority: TaskPriority.medium,
        categoryId: template.categoryId,
        startDate: DateTime(2026, 12, 12),
        dueDate: DateTime(2026, 12, 19),
        dueTimeLabel: '17:00',
        assigneeIds: [owner.id],
        collaboratorIds: const [],
        reviewerIds: const [],
        watcherIds: const [],
        restricted: false,
      );
    }
    return created;
  }

  void resetAllDemoData() {
    userState.reset();
    taskState.reset();
    listState.reset();
    notificationState.reset();
    _placeholderServerUrl = 'https://wtmg-group.example.edu';
    notifyListeners();
  }

  @override
  void dispose() {
    userState.removeListener(_relay);
    taskState.removeListener(_relay);
    listState.removeListener(_relay);
    notificationState.removeListener(_relay);
    userState.dispose();
    taskState.dispose();
    listState.dispose();
    notificationState.dispose();
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
