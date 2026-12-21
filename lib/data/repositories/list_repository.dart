import '../models/category.dart';
import '../models/work_list.dart';

/// Repository interface for personal/work lists, categories, and templates.
///

abstract class ListRepository {
  Future<List<WorkList>> fetchLists();
  Future<List<Category>> fetchCategories();
  Future<List<ListTemplate>> fetchTemplates();
  Future<void> saveList(WorkList list);
}
