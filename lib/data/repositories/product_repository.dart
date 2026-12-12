import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../database/database_helper.dart';
import '../models/product.dart';

class ProductRepository {
  final DatabaseHelper _db;

  ProductRepository({DatabaseHelper? database})
      : _db = database ?? DatabaseHelper.instance;

  Future<Result<List<Product>>> getAll() =>
      guard(() => _db.getAllProducts(), message: AppStrings.productsLoadFailed);

  Future<Result<List<Product>>> search(String query) => guard(
        () => _db.searchProducts(query),
        message: AppStrings.productsSearchFailed,
      );

  Future<Result<Product?>> getByBarcode(String barcode) => guard(
        () => _db.getProductByBarcode(barcode),
        message: AppStrings.posSearchError,
      );

  Future<Result<void>> add(Product product) => guard(
        () async {
          await _db.insertProduct(product);
        },
        message: AppStrings.productsSaveFailed,
        duplicateMessage: AppStrings.productDuplicateBarcode,
      );

  Future<Result<void>> update(Product product) => guard(
        () async {
          await _db.updateProduct(product);
        },
        message: AppStrings.productsSaveFailed,
        duplicateMessage: AppStrings.productDuplicateBarcode,
      );

  Future<Result<void>> delete(int id) => guard(
        () async {
          await _db.deleteProduct(id);
        },
        message: AppStrings.productsDeleteFailed,
      );

  Future<Result<List<Product>>> getLowStock() => guard(
        () => _db.getLowStockProducts(),
        message: AppStrings.productsLowStockFailed,
      );

  Future<Result<List<Product>>> getInactiveProducts() => guard(
        () => _db.getInactiveProducts(),
        message: AppStrings.inactiveLoadFailed,
      );

  Future<Result<void>> restoreProduct(int id) => guard(
        () async {
          await _db.restoreProduct(id);
        },
        message: AppStrings.inactiveRestoreFailed,
      );
}
