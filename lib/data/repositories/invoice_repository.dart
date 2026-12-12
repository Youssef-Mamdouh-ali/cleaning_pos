import '../../core/constants/app_strings.dart';
import '../../core/errors/guard.dart';
import '../../core/errors/result.dart';
import '../database/database_helper.dart';
import '../models/invoice.dart';

class InvoiceRepository {
  final DatabaseHelper _db;

  InvoiceRepository({DatabaseHelper? database})
      : _db = database ?? DatabaseHelper.instance;

  Future<Result<int>> create(Invoice invoice) => guard(
        () => _db.createInvoice(invoice),
    message: AppStrings.posCheckoutFailed,
  );

  Future<Result<List<Invoice>>> getAll({DateTime? from, DateTime? to}) =>
      guard(
            () => _db.getAllInvoices(from: from, to: to),
        message: AppStrings.invoicesLoadFailed,
      );

  Future<Result<List<InvoiceItem>>> getItems(int invoiceId) => guard(
        () => _db.getInvoiceItems(invoiceId),
    message: AppStrings.invoiceItemsLoadFailed,
  );

  Future<Result<double>> getTodayTotal() => guard(
        () => _db.getTodaySalesTotal(),
    message: AppStrings.todaySalesFailed,
  );

  Future<Result<String>> nextNumber(DateTime now) => guard(
        () => _db.nextInvoiceNumber(now),
    message: AppStrings.posCheckoutFailed,
  );

  Future<Result<Invoice?>> getByNumber(String number) => guard(
        () => _db.getInvoiceByNumber(number),
    message: AppStrings.invoicesLoadFailed,
  );
}