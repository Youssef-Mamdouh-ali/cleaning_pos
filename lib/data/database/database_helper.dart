import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../daos/category_dao.dart';
import '../daos/invoice_dao.dart';
import '../daos/product_dao.dart';
import '../daos/purchase_dao.dart';
import '../daos/sales_return_dao.dart';
import '../daos/stats_dao.dart';
import '../models/category.dart';
import '../models/invoice.dart';
import '../models/product.dart';
import '../models/purchase_invoice.dart';
import '../models/sales_return.dart';
import 'app_database.dart';

/// واجهة مؤقتة بنفس أسماء الدوال القديمة.
/// الشغل الفعلي بقى في الـ DAOs. في المرحلة الجاية الـ Repositories
/// هتستخدم الـ DAOs مباشرة ونمسح الملف ده.
class DatabaseHelper {
  DatabaseHelper._internal() {
    final db = AppDatabase.instance;
    _categories = CategoryDao(() => db.database);
    _products = ProductDao(() => db.database);
    _invoices = InvoiceDao(() => db.database);
    _purchases = PurchaseDao(() => db.database);
    _returns = SalesReturnDao(() => db.database);
    _stats = StatsDao(() => db.database);
  }

  static final DatabaseHelper instance = DatabaseHelper._internal();

  late final CategoryDao _categories;
  late final ProductDao _products;
  late final InvoiceDao _invoices;
  late final PurchaseDao _purchases;
  late final SalesReturnDao _returns;
  late final StatsDao _stats;

  Future<Database> get database => AppDatabase.instance.database;

  // Categories
  Future<List<Category>> getAllCategories() => _categories.getAll();
  Future<int> insertCategory(Category c) => _categories.insert(c);
  Future<int> updateCategory(Category c) => _categories.update(c);
  Future<int> deleteCategory(int id) => _categories.delete(id);

  // Products
  Future<List<Product>> getAllProducts() => _products.getAll();
  Future<List<Product>> getInactiveProducts() => _products.getInactive();
  Future<List<Product>> searchProducts(String q) => _products.search(q);
  Future<Product?> getProductByBarcode(String b) => _products.getByBarcode(b);
  Future<int> insertProduct(Product p) => _products.insert(p);
  Future<int> updateProduct(Product p) => _products.update(p);
  Future<int> deleteProduct(int id) => _products.softDelete(id);
  Future<int> restoreProduct(int id) => _products.restore(id);
  Future<List<Product>> getLowStockProducts() => _products.getLowStock();

  // Sales invoices
  Future<int> createInvoice(Invoice i) => _invoices.create(i);
  Future<List<Invoice>> getAllInvoices({DateTime? from, DateTime? to}) =>
      _invoices.getAll(from: from, to: to);
  Future<List<InvoiceItem>> getInvoiceItems(int id) => _invoices.getItems(id);
  Future<double> getTodaySalesTotal() => _invoices.getTodayTotal();
  Future<String> nextInvoiceNumber(DateTime now) => _invoices.nextNumber(now);
  Future<Invoice?> getInvoiceByNumber(String n) => _invoices.getByNumber(n);

  // Purchase invoices
  Future<int> createPurchaseInvoice(PurchaseInvoice i) => _purchases.create(i);
  Future<List<PurchaseInvoice>> getAllPurchaseInvoices({
    DateTime? from,
    DateTime? to,
  }) =>
      _purchases.getAll(from: from, to: to);
  Future<List<PurchaseInvoiceItem>> getPurchaseInvoiceItems(int id) =>
      _purchases.getItems(id);
  Future<double> getTodayPurchasesTotal() => _purchases.getTodayTotal();

  // Sales returns
  Future<int> createSalesReturn(SalesReturn r) => _returns.create(r);

  // Statistics
  Future<Map<String, dynamic>> getStatistics({
    required DateTime from,
    required DateTime to,
  }) =>
      _stats.getStatistics(from: from, to: to);
}