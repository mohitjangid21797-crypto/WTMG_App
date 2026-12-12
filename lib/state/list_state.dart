import 'package:flutter/foundation.dart' hide Category;
import '../data/demo/demo_lists.dart';
import '../data/demo/demo_projects.dart';
import '../data/models/category.dart';
import '../data/models/project.dart';
import '../data/models/work_list.dart';

class ListState extends ChangeNotifier {
  List<WorkList> _lists = List<WorkList>.from(DemoLists.initialLists);
  List<Category> _categories = List<Category>.from(DemoLists.initialCategories);
  final List<ListTemplate> _templates =
      List<ListTemplate>.from(DemoLists.initialTemplates);
  List<Project> _projects = List<Project>.from(DemoProjects.initialProjects);

  List<WorkList> get allLists => List<WorkList>.unmodifiable(_lists);
  List<Category> get categories => List<Category>.unmodifiable(_categories);
  List<ListTemplate> get templates => List<ListTemplate>.unmodifiable(_templates);
  List<Project> get allProjects => List<Project>.unmodifiable(_projects);

  Map<String, WorkList> get listsById => {
        for (final l in _lists) l.id: l,
      };

  Map<String, Category> get categoriesById => {
        for (final c in _categories) c.id: c,
      };

  Map<String, Project> get projectsById => {
        for (final p in _projects) p.id: p,
      };

  void addList(WorkList list) {
    _lists = [list, ..._lists];
    notifyListeners();
  }

  void updateList(WorkList updated) {
    _lists = _lists.map((l) => l.id == updated.id ? updated : l).toList();
    notifyListeners();
  }

  void deleteList(String listId) {
    _lists = _lists.where((l) => l.id != listId).toList();
    notifyListeners();
  }

  void addCategory(Category category) {
    _categories = [..._categories, category];
    notifyListeners();
  }

  void deleteCategory(String categoryId) {
    _categories = _categories.where((c) => c.id != categoryId).toList();
    notifyListeners();
  }

  void addProject(Project project) {
    _projects = [project, ..._projects];
    notifyListeners();
  }

  void updateProject(Project updated) {
    _projects = _projects.map((p) => p.id == updated.id ? updated : p).toList();
    notifyListeners();
  }

  void deleteProject(String projectId) {
    _projects = _projects.where((p) => p.id != projectId).toList();
    _lists = _lists.map((l) {
      if (l.projectId != projectId) return l;
      return WorkList(
        id: l.id,
        name: l.name,
        description: l.description,
        type: l.type,
        ownerId: l.ownerId,
        categoryId: l.categoryId,
        visibilityLabel: l.visibilityLabel,
        sharedWithUserIds: l.sharedWithUserIds,
        seniorVisibilityEnabled: l.seniorVisibilityEnabled,
      );
    }).toList();
    notifyListeners();
  }

  void replaceState({
    required List<WorkList> lists,
    required List<Category> categories,
    required List<Project> projects,
  }) {
    _lists = lists;
    _categories = categories;
    _projects = projects;
    notifyListeners();
  }

  void reset() {
    _lists = List<WorkList>.from(DemoLists.initialLists);
    _categories = List<Category>.from(DemoLists.initialCategories);
    _projects = List<Project>.from(DemoProjects.initialProjects);
    notifyListeners();
  }
}
