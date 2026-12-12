import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../database/database_helper.dart';
import '../models/purchase_invoice.dart';

class PurchaseRepository {
  final DatabaseHelper _db;

  PurchaseRepository({DatabaseHelper? database})
      : _db = database ?? DatabaseHelper.instance;

  Future<Result<int>> create(PurchaseInvoice invoice) => guard(
        () => _db.createPurchaseInvoice(invoice),
        message: AppStrings.purchasesSaveFailed,
      );

  Future<Result<List<PurchaseInvoice>>> getAll({
    DateTime? from,
    DateTime? to,
  }) =>
      guard(
        () => _db.getAllPurchaseInvoices(from: from, to: to),
        message: AppStrings.purchasesLoadFailed,
      );

  Future<Result<List<PurchaseInvoiceItem>>> getItems(int invoiceId) => guard(
        () => _db.getPurchaseInvoiceItems(invoiceId),
        message: AppStrings.purchaseItemsLoadFailed,
      );

  Future<Result<double>> getTodayTotal() => guard(
        () => _db.getTodayPurchasesTotal(),
        message: AppStrings.todayPurchasesFailed,
      );
}
