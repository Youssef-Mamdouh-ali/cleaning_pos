import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../database/database_helper.dart';
import '../models/sales_return.dart';

class SalesReturnRepository {
  final DatabaseHelper _db;

  SalesReturnRepository({DatabaseHelper? databaseHelper})
      : _db = databaseHelper ?? DatabaseHelper.instance;

  Future<Result<int>> createSalesReturn(SalesReturn salesReturn) => guard(
        () => _db.createSalesReturn(salesReturn),
    message: AppStrings.returnsSaveFailed,
  );
}