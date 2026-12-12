import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../database/database_helper.dart';
import '../models/category.dart';

class CategoryRepository {
  final DatabaseHelper _db;

  CategoryRepository({DatabaseHelper? database})
      : _db = database ?? DatabaseHelper.instance;

  Future<Result<List<Category>>> getAll() => guard(
        () => _db.getAllCategories(),
    message: AppStrings.categoriesLoadFailed,
  );

  Future<Result<void>> add(Category category) => guard(
        () async {
      await _db.insertCategory(category);
    },
    message: AppStrings.categoriesSaveFailed,
    duplicateMessage: AppStrings.categoryDuplicate,
  );

  Future<Result<void>> update(Category category) => guard(
        () async {
      await _db.updateCategory(category);
    },
    message: AppStrings.categoriesSaveFailed,
    duplicateMessage: AppStrings.categoryDuplicate,
  );

  Future<Result<void>> delete(int id) => guard(
        () async {
      await _db.deleteCategory(id);
    },
    message: AppStrings.categoriesDeleteFailed,
  );
}