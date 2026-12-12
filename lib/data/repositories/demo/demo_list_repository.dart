import '../../demo/demo_lists.dart';
import '../../models/category.dart';
import '../../models/work_list.dart';
import '../list_repository.dart';

class DemoListRepository implements ListRepository {
  final List<WorkList> _lists = List<WorkList>.from(DemoLists.initialLists);
  final List<Category> _categories =
      List<Category>.from(DemoLists.initialCategories);
  final List<ListTemplate> _templates =
      List<ListTemplate>.from(DemoLists.initialTemplates);

  @override
  Future<List<WorkList>> fetchLists() async => List<WorkList>.from(_lists);

  @override
  Future<List<Category>> fetchCategories() async =>
      List<Category>.from(_categories);

  @override
  Future<List<ListTemplate>> fetchTemplates() async =>
      List<ListTemplate>.from(_templates);

  @override
  Future<void> saveList(WorkList list) async {
    final index = _lists.indexWhere((l) => l.id == list.id);
    if (index >= 0) {
      _lists[index] = list;
    } else {
      _lists.insert(0, list);
    }
  }
}
