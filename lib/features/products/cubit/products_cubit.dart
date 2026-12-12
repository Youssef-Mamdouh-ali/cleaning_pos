import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:bloc/bloc.dart';

import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final ProductRepository _repository;

  ProductsCubit({
    required ProductRepository repository,
  })  : _repository = repository,
        super(const ProductsInitial()) {
    loadProducts();
  }

// ============================================================
// Load Products
// ============================================================

  Future<void> loadProducts() async {
    final currentState = state;

    String searchQuery = '';

    if (currentState is ProductsLoaded) {
      searchQuery = currentState.searchQuery;
    }

    emit(const ProductsLoading());

    final result = searchQuery.isEmpty
        ? await _repository.getAll()
        : await _repository.search(searchQuery);

    if (result.isSuccess) {
      emit(
        ProductsLoaded(
          products: result.dataOrNull ?? [],
          searchQuery: searchQuery,
        ),
      );
    } else {
      emit(
        ProductsError(
          result.errorOrNull ?? AppStrings.productsLoadFailed,
        ),
      );
    }
  }

// ============================================================
// Search
// ============================================================

  Future<void> search(String query) async {
    final searchQuery = query.trim();

    final result = searchQuery.isEmpty
        ? await _repository.getAll()
        : await _repository.search(searchQuery);

    if (result.isSuccess) {
      emit(
        ProductsLoaded(
          products: result.dataOrNull ?? [],
          searchQuery: searchQuery,
        ),
      );
    } else {
      emit(
        ProductsError(
          result.errorOrNull ?? AppStrings.productsSearchFailed,
        ),
      );
    }
  }

// ============================================================
// Save Product
// ============================================================

  Future<bool> saveProduct(Product product) async {
    final result = product.id == null
        ? await _repository.add(product)
        : await _repository.update(product);

    if (result.isFailure) {
      emit(
        ProductsError(
          result.errorOrNull ?? AppStrings.productsSaveFailed,
        ),
      );

      return false;
    }

    await loadProducts();

    return true;
  }

// ============================================================
// Delete Product
// ============================================================

  Future<bool> deleteProduct(int id) async {
    final result = await _repository.delete(id);

    if (result.isFailure) {
      emit(
        ProductsError(
          result.errorOrNull ?? AppStrings.productsDeleteFailed,
        ),
      );

      return false;
    }

    await loadProducts();

    return true;
  }
}
