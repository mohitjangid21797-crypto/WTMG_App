import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import '../data/demo/demo_data.dart';
import '../data/models/academic_rank.dart';
import '../data/models/admin_role.dart';
import '../data/models/app_notification.dart';
import '../data/models/app_user.dart';
import '../data/models/category.dart';
import '../data/models/project.dart';
import '../data/models/task.dart';
import '../data/models/task_comment.dart';
import '../data/models/task_priority.dart';
import '../data/models/task_status.dart';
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
  String _placeholderServerUrl = '';
  List<DemoAppRelease> _releases = List<DemoAppRelease>.from(DemoData.releases);

  ThemeMode get themeMode => _themeMode;
  String get placeholderServerUrl => _placeholderServerUrl;
  List<DemoAppRelease> get releases => List<DemoAppRelease>.unmodifiable(_releases);

  void _relay() => notifyListeners();

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }

  void setPlaceholderServerUrl(String url) {
    _placeholderServerUrl = url;
    notifyListeners();
  }

  void addRelease(DemoAppRelease release) {
    _releases = [release, ..._releases];
    notifyListeners();
  }

  List<Project> get visibleProjects {
    final viewer = userState.currentUserOrNull;
    if (viewer == null) return const [];
    return listState.allProjects
        .where((p) => DemoData.canViewProject(p, viewer))
        .toList();
  }

  List<WorkList> get visibleLists {
    final viewer = userState.currentUserOrNull;
    if (viewer == null) return const [];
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
    final viewer = userState.currentUserOrNull;
    if (viewer == null) return const [];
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

  void deleteListAndTasks(String listId) {
    taskState.deleteTasksForList(listId);
    listState.deleteList(listId);
  }

  void deleteProjectAndUnlink(String projectId) {
    taskState.clearProjectFromTasks(projectId);
    listState.deleteProject(projectId);
  }

  WorkList createListFromTemplate(ListTemplate template, {String? customName}) {
    final owner = userState.currentUser;
    Category? targetCategory;
    for (final c in listState.categories) {
      if (c.id == template.categoryId ||
          c.name.toLowerCase() == template.categoryId.toLowerCase()) {
        targetCategory = c;
        break;
      }
    }
    if (targetCategory == null) {
      targetCategory = Category(
        id: 'cat-${DateTime.now().millisecondsSinceEpoch}',
        name: template.categoryId,
        iconLabel: 'modeling',
        displayColor: const Color(0xFF1D4ED8),
        description: 'Created for ${template.name}',
      );
      listState.addCategory(targetCategory);
    }

    final listId = 'lst-${DateTime.now().millisecondsSinceEpoch}';
    final created = WorkList(
      id: listId,
      name: (customName == null || customName.trim().isEmpty)
          ? template.name
          : customName.trim(),
      description: template.description,
      type: template.defaultType,
      ownerId: owner.id,
      categoryId: targetCategory.id,
      visibilityLabel: template.defaultType == WorkListType.personal
          ? 'Personal list · Private to owner'
          : 'Work list · Senior & team visibility',
      seniorVisibilityEnabled: template.defaultType == WorkListType.work,
    );
    listState.addList(created);
    final now = DateTime.now();
    for (var i = 0; i < template.sampleTaskTitles.length; i++) {
      taskState.createNewTask(
        title: template.sampleTaskTitles[i],
        description: 'Created from template "${template.name}".',
        listId: created.id,
        ownerId: owner.id,
        priority: TaskPriority.medium,
        categoryId: targetCategory.id,
        startDate: now,
        dueDate: now.add(const Duration(days: 7)),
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

  String exportWorkspaceJson() {
    final payload = {
      'groupDetails': {
        'groupName': userState.groupDetails.groupName,
        'institution': userState.groupDetails.institution,
        'department': userState.groupDetails.department,
        'policySummary': userState.groupDetails.policySummary,
        'seniorVisibilityDefault': userState.groupDetails.seniorVisibilityDefault,
        'requireApprovalForNewMembers':
            userState.groupDetails.requireApprovalForNewMembers,
      },
      'currentUserId': userState.currentUser.id,
      'users': userState.users
          .map((u) => {
                'id': u.id,
                'displayName': u.displayName,
                'emailPlaceholder': u.emailPlaceholder,
                'academicRank': u.academicRank.name,
                'adminRoles': u.adminRoles.map((r) => r.name).toList(),
                'avatarColor': u.avatarColor.toARGB32(),
                'supervisorIds': u.supervisorIds,
                'coSupervisorIds': u.coSupervisorIds,
                'mentorIds': u.mentorIds,
                'researchFocus': u.researchFocus,
              })
          .toList(),
      'categories': listState.categories
          .map((c) => {
                'id': c.id,
                'name': c.name,
                'iconLabel': c.iconLabel,
                'displayColor': c.displayColor.toARGB32(),
                'description': c.description,
              })
          .toList(),
      'projects': listState.allProjects
          .map((p) => {
                'id': p.id,
                'name': p.name,
                'description': p.description,
                'ownerId': p.ownerId,
                'startDate': p.startDate.toIso8601String(),
                'dueDate': p.dueDate.toIso8601String(),
                'progress': p.progress,
                'visibleToWholeGroup': p.visibleToWholeGroup,
                'visibilityLabel': p.visibilityLabel,
                'members': p.members
                    .map((m) => {'userId': m.userId, 'role': m.role.name})
                    .toList(),
              })
          .toList(),
      'lists': listState.allLists
          .map((l) => {
                'id': l.id,
                'name': l.name,
                'description': l.description,
                'type': l.type.name,
                'ownerId': l.ownerId,
                'categoryId': l.categoryId,
                'projectId': l.projectId,
                'visibilityLabel': l.visibilityLabel,
                'sharedWithUserIds': l.sharedWithUserIds,
                'seniorVisibilityEnabled': l.seniorVisibilityEnabled,
              })
          .toList(),
      'tasks': taskState.allTasks
          .map((t) => {
                'id': t.id,
                'title': t.title,
                'description': t.description,
                'listId': t.listId,
                'projectId': t.projectId,
                'ownerId': t.ownerId,
                'status': t.status.name,
                'priority': t.priority.name,
                'categoryId': t.categoryId,
                'startDate': t.startDate.toIso8601String(),
                'dueDate': t.dueDate.toIso8601String(),
                'dueTimeLabel': t.dueTimeLabel,
                'assigneeIds': t.assigneeIds,
                'collaboratorIds': t.collaboratorIds,
                'reviewerIds': t.reviewerIds,
                'watcherIds': t.watcherIds,
                'dependencyIds': t.dependencyIds,
                'restricted': t.restricted,
                'progress': t.progress,
                'reviewDecision': t.reviewDecision.name,
                'reviewNotes': t.reviewNotes,
              })
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  bool importWorkspaceJson(String raw) {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final rawUsers = (data['users'] as List<dynamic>? ?? []);
      if (rawUsers.isEmpty) return false;

      final parsedUsers = rawUsers.map((item) {
        final m = item as Map<String, dynamic>;
        final rankName = m['academicRank'] as String? ?? 'other';
        final rank = AcademicRank.values.firstWhere(
          (e) => e.name == rankName,
          orElse: () => AcademicRank.other,
        );
        final roleNames = (m['adminRoles'] as List<dynamic>? ?? []).cast<String>();
        final roles = roleNames
            .map((rn) => AdminRole.values.where((r) => r.name == rn))
            .expand((e) => e)
            .toList();
        return AppUser(
          id: m['id'] as String,
          displayName: m['displayName'] as String? ?? 'Member',
          emailPlaceholder: m['emailPlaceholder'] as String? ?? '',
          academicRank: rank,
          adminRoles: roles,
          avatarColor: Color((m['avatarColor'] as int?) ?? 0xFF1D4ED8),
          supervisorIds: (m['supervisorIds'] as List<dynamic>? ?? []).cast<String>(),
          coSupervisorIds: (m['coSupervisorIds'] as List<dynamic>? ?? []).cast<String>(),
          mentorIds: (m['mentorIds'] as List<dynamic>? ?? []).cast<String>(),
          researchFocus: m['researchFocus'] as String? ?? '',
        );
      }).toList();

      final rawCats = (data['categories'] as List<dynamic>? ?? []);
      final parsedCats = rawCats.map((item) {
        final m = item as Map<String, dynamic>;
        return Category(
          id: m['id'] as String,
          name: m['name'] as String? ?? 'Category',
          iconLabel: m['iconLabel'] as String? ?? 'folder',
          displayColor: Color((m['displayColor'] as int?) ?? 0xFF1D4ED8),
          description: m['description'] as String? ?? '',
        );
      }).toList();

      final rawProjects = (data['projects'] as List<dynamic>? ?? []);
      final parsedProjects = rawProjects.map((item) {
        final m = item as Map<String, dynamic>;
        final members = (m['members'] as List<dynamic>? ?? []).map((mm) {
          final mem = mm as Map<String, dynamic>;
          final role = ProjectMemberRole.values.firstWhere(
            (r) => r.name == (mem['role'] as String? ?? 'member'),
            orElse: () => ProjectMemberRole.member,
          );
          return ProjectMemberAssignment(
            userId: mem['userId'] as String,
            role: role,
          );
        }).toList();
        return Project(
          id: m['id'] as String,
          name: m['name'] as String? ?? 'Project',
          description: m['description'] as String? ?? '',
          ownerId: m['ownerId'] as String? ?? parsedUsers.first.id,
          startDate: DateTime.tryParse(m['startDate'] as String? ?? '') ?? DateTime.now(),
          dueDate: DateTime.tryParse(m['dueDate'] as String? ?? '') ?? DateTime.now(),
          progress: (m['progress'] as num?)?.toInt() ?? 0,
          visibleToWholeGroup: m['visibleToWholeGroup'] as bool? ?? true,
          visibilityLabel: m['visibilityLabel'] as String? ?? 'Visible to whole group',
          members: members,
        );
      }).toList();

      final rawLists = (data['lists'] as List<dynamic>? ?? []);
      final parsedLists = rawLists.map((item) {
        final m = item as Map<String, dynamic>;
        final type = (m['type'] as String?) == 'personal'
            ? WorkListType.personal
            : WorkListType.work;
        return WorkList(
          id: m['id'] as String,
          name: m['name'] as String? ?? 'List',
          description: m['description'] as String? ?? '',
          type: type,
          ownerId: m['ownerId'] as String? ?? parsedUsers.first.id,
          categoryId: m['categoryId'] as String? ?? '',
          projectId: m['projectId'] as String?,
          visibilityLabel: m['visibilityLabel'] as String? ?? '',
          sharedWithUserIds:
              (m['sharedWithUserIds'] as List<dynamic>? ?? []).cast<String>(),
          seniorVisibilityEnabled: m['seniorVisibilityEnabled'] as bool? ?? false,
        );
      }).toList();

      final rawTasks = (data['tasks'] as List<dynamic>? ?? []);
      final parsedTasks = rawTasks.map((item) {
        final m = item as Map<String, dynamic>;
        final status = TaskStatus.values.firstWhere(
          (s) => s.name == (m['status'] as String? ?? 'todo'),
          orElse: () => TaskStatus.todo,
        );
        final priority = TaskPriority.values.firstWhere(
          (p) => p.name == (m['priority'] as String? ?? 'medium'),
          orElse: () => TaskPriority.medium,
        );
        final decision = ReviewDecision.values.firstWhere(
          (d) => d.name == (m['reviewDecision'] as String? ?? 'pending'),
          orElse: () => ReviewDecision.pending,
        );
        return Task(
          id: m['id'] as String,
          title: m['title'] as String? ?? 'Task',
          description: m['description'] as String? ?? '',
          listId: m['listId'] as String? ?? '',
          projectId: m['projectId'] as String?,
          ownerId: m['ownerId'] as String? ?? parsedUsers.first.id,
          status: status,
          priority: priority,
          categoryId: m['categoryId'] as String? ?? '',
          startDate: DateTime.tryParse(m['startDate'] as String? ?? '') ?? DateTime.now(),
          dueDate: DateTime.tryParse(m['dueDate'] as String? ?? '') ?? DateTime.now(),
          dueTimeLabel: m['dueTimeLabel'] as String? ?? '17:00',
          assigneeIds: (m['assigneeIds'] as List<dynamic>? ?? []).cast<String>(),
          collaboratorIds:
              (m['collaboratorIds'] as List<dynamic>? ?? []).cast<String>(),
          reviewerIds: (m['reviewerIds'] as List<dynamic>? ?? []).cast<String>(),
          watcherIds: (m['watcherIds'] as List<dynamic>? ?? []).cast<String>(),
          dependencyIds:
              (m['dependencyIds'] as List<dynamic>? ?? []).cast<String>(),
          restricted: m['restricted'] as bool? ?? false,
          progress: (m['progress'] as num?)?.toInt() ?? 0,
          reviewDecision: decision,
          reviewNotes: m['reviewNotes'] as String?,
        );
      }).toList();

      final gd = data['groupDetails'] as Map<String, dynamic>?;
      final groupDetails = gd == null
          ? DemoData.initialGroupDetails
          : DemoData.initialGroupDetails.copyWith(
              groupName: gd['groupName'] as String?,
              institution: gd['institution'] as String?,
              department: gd['department'] as String?,
              policySummary: gd['policySummary'] as String?,
              seniorVisibilityDefault: gd['seniorVisibilityDefault'] as bool?,
              requireApprovalForNewMembers:
                  gd['requireApprovalForNewMembers'] as bool?,
            );

      userState.replaceState(
        users: parsedUsers,
        currentUserId: data['currentUserId'] as String? ?? parsedUsers.first.id,
        approvals: const [],
        groupDetails: groupDetails,
      );
      listState.replaceState(
        lists: parsedLists,
        categories: parsedCats,
        projects: parsedProjects,
      );
      taskState.replaceState(
        tasks: parsedTasks,
        comments: const <TaskComment>[],
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  void resetAllDemoData() {
    userState.reset();
    taskState.reset();
    listState.reset();
    notificationState.reset();
    _releases = List<DemoAppRelease>.from(DemoData.releases);
    _placeholderServerUrl = '';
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
