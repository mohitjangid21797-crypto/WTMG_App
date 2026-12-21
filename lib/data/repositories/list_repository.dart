import '../models/category.dart';
import '../models/work_list.dart';

/// Repository interface for personal/work lists and categories.

abstract class ListRepository {
  Future<List<WorkList>> fetchLists();
  Future<List<Category>> fetchCategories();
  Future<void> saveList(WorkList list);
}
