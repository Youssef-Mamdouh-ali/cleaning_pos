import '../../../data/models/product.dart';

sealed class ProductsState {
  const ProductsState();
}

// ============================================================
// Initial
// ============================================================

class ProductsInitial extends ProductsState {
  const ProductsInitial();
}

// ============================================================
// Loading
// ============================================================

class ProductsLoading extends ProductsState {
  const ProductsLoading();
}

// ============================================================
// Loaded
// ============================================================

class ProductsLoaded extends ProductsState {
  final List<Product> products;
  final String searchQuery;

  const ProductsLoaded({
    required this.products,
    required this.searchQuery,
  });
}

// ============================================================
// Error
// ============================================================

class ProductsError extends ProductsState {
  final String message;

  const ProductsError(this.message);
}
