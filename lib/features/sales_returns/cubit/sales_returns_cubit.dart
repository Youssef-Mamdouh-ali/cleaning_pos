import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/features/sales_returns/cubit/sales_returns_state.dart';
import 'package:bloc/bloc.dart';

import '../../../data/models/sales_return.dart';
import '../../../data/repositories/invoice_repository.dart';
import '../../../data/repositories/product_repository.dart';
import '../../../data/repositories/sales_return_repository.dart';
import '../../products/cubit/products_cubit.dart';

class SalesReturnCubit extends Cubit<SalesReturnState> {
  final SalesReturnRepository _repository;
  final ProductRepository _productRepository;
  final InvoiceRepository _invoiceRepository;
  final ProductsCubit _productsCubit;

  SalesReturnCubit({
    required SalesReturnRepository repository,
    required ProductRepository productRepository,
    required InvoiceRepository invoiceRepository,
    required ProductsCubit productsCubit,
  })  : _repository = repository,
        _productRepository = productRepository,
        _invoiceRepository = invoiceRepository,
        _productsCubit = productsCubit,
        super(SalesReturnInitial());

  // ============================================================
  // Add Item
  // ============================================================

  void addItem({
    required int productId,
    required String productName,
    required int quantity,
    required double unitPrice,
  }) {
    if (quantity <= 0) {
      _setError(
        AppStrings.purchasesQtyPositive,
      );

      return;
    }

    if (unitPrice < 0) {
      _setError(
        AppStrings.valPriceNegative,
      );

      return;
    }

    final currentItems = _currentItems;

    final existingIndex = currentItems.indexWhere(
      (item) => item.productId == productId,
    );

    // ==========================================================
    // Product Already Exists
    // ==========================================================

    if (existingIndex != -1) {
      final existingItem = currentItems[existingIndex];

      final updatedItem = existingItem.copyWith(
        quantity: existingItem.quantity + quantity,
      );

      final updatedItems = [...currentItems];

      updatedItems[existingIndex] = updatedItem;

      _emitItems(updatedItems);

      return;
    }

    // ==========================================================
    // Add New Product
    // ==========================================================

    final item = SalesReturnItem(
      productId: productId,
      productName: productName,
      quantity: quantity,
      unitPrice: unitPrice,
    );

    _emitItems([
      ...currentItems,
      item,
    ]);
  }

  // ============================================================
  // Update Quantity
  // ============================================================

  void updateQuantity({
    required int productId,
    required int quantity,
  }) {
    if (quantity <= 0) {
      removeItem(productId);
      return;
    }

    final updatedItems = _currentItems.map((item) {
      if (item.productId == productId) {
        return item.copyWith(
          quantity: quantity,
        );
      }

      return item;
    }).toList();

    _emitItems(updatedItems);
  }

  // ============================================================
  // Increase Quantity
  // ============================================================

  void increaseQuantity(int productId) {
    final updatedItems = _currentItems.map((item) {
      if (item.productId == productId) {
        return item.copyWith(
          quantity: item.quantity + 1,
        );
      }

      return item;
    }).toList();

    _emitItems(updatedItems);
  }

  // ============================================================
  // Decrease Quantity
  // ============================================================

  void decreaseQuantity(int productId) {
    final updatedItems = _currentItems
        .map((item) {
          if (item.productId == productId) {
            final newQuantity = item.quantity - 1;

            if (newQuantity <= 0) {
              return null;
            }

            return item.copyWith(
              quantity: newQuantity,
            );
          }

          return item;
        })
        .whereType<SalesReturnItem>()
        .toList();

    _emitItems(updatedItems);
  }

  // ============================================================
  // Remove Item
  // ============================================================

  void removeItem(int productId) {
    final updatedItems = _currentItems
        .where(
          (item) => item.productId != productId,
        )
        .toList();

    _emitItems(updatedItems);
  }

  // ============================================================
  // Clear
  // ============================================================

  void clear() {
    emit(
      SalesReturnLoaded(
        items: const [],
      ),
    );
  }

  // ============================================================
  // Save Return
  // ============================================================

  Future<SalesReturn?> saveReturn({
    String? originalInvoiceNumber,
    String? reason,
  }) async {
    final items = _currentItems;

    // ... (فحص items.isEmpty وفحص الكميات زي ما هم) ...

    // تحويل رقم الفاتورة (النص) إلى id داخلي.
    int? originalInvoiceId;
    final number = originalInvoiceNumber?.trim() ?? '';

    if (number.isNotEmpty) {
      final invoiceResult = await _invoiceRepository.getByNumber(number);

      if (invoiceResult.isFailure) {
        _setError(invoiceResult.errorOrNull ?? AppStrings.returnsSaveFailed);
        return null;
      }

      final invoice = invoiceResult.dataOrNull;

      if (invoice == null) {
        _setError(AppStrings.returnsInvoiceNotFound);
        return null;
      }

      originalInvoiceId = invoice.id;
    }

    emit(SalesReturnLoading());
    // ... باقي الدالة زي ما هي (بتستخدم originalInvoiceId) ...

    // ==========================================================
    // Validate Items
    // ==========================================================

    if (items.isEmpty) {
      _setError(
        AppStrings.returnsMinOneProduct,
      );

      return null;
    }

    // ==========================================================
    // Validate Quantities
    // ==========================================================

    for (final item in items) {
      if (item.quantity <= 0) {
        _setError(
          AppStrings.returnsInvalidItemQty(item.productName),
        );

        return null;
      }
    }

    // ==========================================================
    // Loading
    // ==========================================================

    emit(
      SalesReturnLoading(),
    );

    // ==========================================================
    // Generate Return Number
    // ==========================================================

    final now = DateTime.now();

    final returnNumber = 'RET-${now.millisecondsSinceEpoch}';

    // ==========================================================
    // Create Sales Return
    // ==========================================================

    final salesReturn = SalesReturn(
      returnNumber: returnNumber,
      originalInvoiceId: originalInvoiceId,
      date: now,
      reason: reason,
      items: items,
    );

    // ==========================================================
    // Save
    // ==========================================================

    final result = await _repository.createSalesReturn(
      salesReturn,
    );

    // ==========================================================
    // Failure
    // ==========================================================

    if (result.isFailure) {
      emit(
        SalesReturnLoaded(
          items: items,
          errorMessage: result.errorOrNull ?? AppStrings.returnsSaveFailed,
        ),
      );

      return null;
    }

    // ==========================================================
    // Refresh Products
    // ==========================================================

    await _productsCubit.loadProducts();

    // ==========================================================
    // Clear Return
    // ==========================================================

    emit(
      SalesReturnLoaded(
        items: const [],
      ),
    );

    // ==========================================================
    // Return Saved Sales Return
    // ==========================================================

    return salesReturn;
  }

  // ============================================================
  // Current Items
  // ============================================================

  List<SalesReturnItem> get _currentItems {
    final currentState = state;

    if (currentState is SalesReturnLoaded) {
      return currentState.items;
    }

    return const [];
  }

  // ============================================================
  // Emit Items
  // ============================================================

  void _emitItems(
    List<SalesReturnItem> items,
  ) {
    emit(
      SalesReturnLoaded(
        items: items,
      ),
    );
  }

  // ============================================================
  // Error
  // ============================================================

  void _setError(String message) {
    emit(
      SalesReturnLoaded(
        items: _currentItems,
        errorMessage: message,
      ),
    );
  }

  /// يدور على المنتج في الداتا بيز مباشرة (مش في قائمة مفلترة).
  Future<void> addByBarcode(String barcode) async {
    final trimmed = barcode.trim();
    if (trimmed.isEmpty) return;

    final result = await _productRepository.getByBarcode(trimmed);

    if (result.isFailure) {
      _setError(result.errorOrNull ?? AppStrings.posSearchError);
      return;
    }

    final product = result.dataOrNull;

    if (product == null || product.id == null) {
      _setError(AppStrings.returnsBarcodeNotFound);
      return;
    }

    addItem(
      productId: product.id!,
      productName: product.name,
      quantity: 1,
      unitPrice: product.price,
    );
  }
}
