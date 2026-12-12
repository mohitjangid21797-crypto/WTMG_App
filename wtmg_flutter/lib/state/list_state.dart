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

  void addCategory(Category category) {
    _categories = [..._categories, category];
    notifyListeners();
  }

  void reset() {
    _lists = List<WorkList>.from(DemoLists.initialLists);
    _categories = List<Category>.from(DemoLists.initialCategories);
    _projects = List<Project>.from(DemoProjects.initialProjects);
    notifyListeners();
  }
}
