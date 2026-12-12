part of 'inactive_products_cubit.dart';

@immutable
sealed class InactiveProductsState {}

// ============================================================
// Initial
// ============================================================

final class InactiveProductsInitial extends InactiveProductsState {}

// ============================================================
// Loading
// ============================================================

final class InactiveProductsLoading extends InactiveProductsState {}

// ============================================================
// Loaded
// ============================================================

final class InactiveProductsLoaded extends InactiveProductsState {
  final List<Product> products;

  InactiveProductsLoaded({
    required this.products,
  });
}

// ============================================================
// Error
// ============================================================

final class InactiveProductsError extends InactiveProductsState {
  final String message;

  InactiveProductsError(this.message);
}
