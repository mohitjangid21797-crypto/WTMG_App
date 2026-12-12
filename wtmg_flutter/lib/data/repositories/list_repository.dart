import '../models/category.dart';
import '../models/work_list.dart';

/// Repository interface for personal/work lists, categories, and templates.
///
/// TODO(integration): Enforce server-side sharing policies and sync list updates.
abstract class ListRepository {
  Future<List<WorkList>> fetchLists();
  Future<List<Category>> fetchCategories();
  Future<List<ListTemplate>> fetchTemplates();
  Future<void> saveList(WorkList list);
}
