import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../data/models/category.dart';
import '../../../data/models/product.dart';
import '../../products/cubit/products_cubit.dart';
import '../../products/cubit/products_state.dart';
import '../../products/widgets/product_form_dialog.dart';

class CategoryProductsDialog extends StatefulWidget {
  final Category category;

  const CategoryProductsDialog({
    super.key,
    required this.category,
  });

  @override
  State<CategoryProductsDialog> createState() => _CategoryProductsDialogState();
}

class _CategoryProductsDialogState extends State<CategoryProductsDialog> {
  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

// ============================================================
// Search
// ============================================================

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  void _clearSearch() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
    });
  }

  List<Product> _filterProducts(
    List<Product> products,
  ) {
    if (_searchQuery.isEmpty) {
      return products;
    }

    return products.where((product) {
      final name = product.name.toLowerCase();
      final barcode = product.barcode.toLowerCase();

      return name.contains(_searchQuery) || barcode.contains(_searchQuery);
    }).toList();
  }

// ============================================================
// Edit Product
// ============================================================

  Future<void> _editProduct(
    Product product,
  ) async {
    await showProductFormDialog(
      context,
      product: product,
    );

// ------------------------------------------------------------
// ProductsCubit will reload the products after saving.
// BlocBuilder below will automatically rebuild.
// ------------------------------------------------------------
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        maxWidth: 950,
        maxHeight: 650,
      ),
      decoration: BoxDecoration(
        color: AppColors.scaffold,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const[
          BoxShadow(
            color: AppColors.shadowStrong,
            blurRadius: 40,
            offset:  Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(
            context,
          ),
          _buildSearchField(),
          Expanded(
            child: _buildProducts(
              context,
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// Header
// ============================================================

  Widget _buildHeader(
    BuildContext context,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        24,
        20,
        20,
        20,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(
                alpha: 0.1,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.category_rounded,
              color: AppColors.primary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.category.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  AppStrings.categoryProductsSubtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.pop(context);
            },
            tooltip: AppStrings.close,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.surfaceMuted,
            ),
            icon: const Icon(
              Icons.close_rounded,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// Search Field
// ============================================================

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        16,
        20,
        8,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: AppStrings.searchByNameOrBarcode,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.primary,
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: _clearSearch,
                  tooltip: AppStrings.clearSearch,
                  icon: const Icon(
                    Icons.close_rounded,
                  ),
                )
              : null,
          filled: true,
          fillColor: AppColors.surface,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.border,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

// ============================================================
// Products
// ============================================================

  Widget _buildProducts(
    BuildContext context,
  ) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        if (state is ProductsLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (state is ProductsError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(
                color: AppColors.danger,
              ),
            ),
          );
        }

        if (state is ProductsLoaded) {
          final categoryProducts = state.products
              .where(
                (product) => product.categoryId == widget.category.id,
              )
              .toList();

          final filteredProducts = _filterProducts(
            categoryProducts,
          );

          if (filteredProducts.isEmpty) {
            return _buildEmptyProducts(
              isSearching: _searchQuery.isNotEmpty,
            );
          }

          return Column(
            children: [
              _buildProductsSummary(
                allProducts: categoryProducts,
                filteredProducts: filteredProducts,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _buildProductsList(
                  filteredProducts,
                ),
              ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

// ============================================================
// Products Summary
// ============================================================

  Widget _buildProductsSummary({
    required List<Product> allProducts,
    required List<Product> filteredProducts,
  }) {
    final totalQuantity = filteredProducts.fold<int>(
      0,
      (sum, product) => sum + product.quantity,
    );

    final isSearching = _searchQuery.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        20,
        8,
        20,
        0,
      ),
      child: Row(
        children: [
          _SummaryCard(
            icon: Icons.inventory_2_outlined,
            title: isSearching
                ? AppStrings.categoryProductsSearchResults
                : AppStrings.navProducts,
            value: isSearching
                ? '${filteredProducts.length}'
                : '${allProducts.length}',
            color: AppColors.primary,
          ),
          const SizedBox(width: 12),
          _SummaryCard(
            icon: Icons.layers_outlined,
            title: AppStrings.categoryProductsTotalQty,
            value: '$totalQuantity',
            color: AppColors.info,
          ),
        ],
      ),
    );
  }

// ============================================================
// Products List
// ============================================================

  Widget _buildProductsList(
    List<Product> products,
  ) {
    final currencyFormatter = NumberFormat.currency(
      locale: 'ar_EG',
      symbol: AppStrings.currency,
      decimalDigits: 2,
    );

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20,
      ),
      itemCount: products.length,
      separatorBuilder: (_, __) {
        return const SizedBox(
          height: 8,
        );
      },
      itemBuilder: (context, index) {
        final product = products[index];

        final isLowStock = product.quantity <= product.minQuantityAlert;

        return Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: () {
              _editProduct(product);
            },
            borderRadius: BorderRadius.circular(14),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: Row(
                children: [
// --------------------------------------------------
// Product Icon
// --------------------------------------------------

                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(
                        alpha: 0.08,
                      ),
                      borderRadius: BorderRadius.circular(
                        12,
                      ),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.primary,
                      size: 22,
                    ),
                  ),

                  const SizedBox(
                    width: 14,
                  ),

// --------------------------------------------------
// Product Info
// --------------------------------------------------

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(
                          height: 5,
                        ),
                        Text(
                          AppStrings.categoryProductBarcode(product.barcode),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(
                    width: 12,
                  ),

// --------------------------------------------------
// Stock
// --------------------------------------------------

                  _buildStockBadge(
                    product,
                    isLowStock,
                  ),

                  const SizedBox(
                    width: 20,
                  ),

// --------------------------------------------------
// Price
// --------------------------------------------------

                  SizedBox(
                    width: 100,
                    child: Text(
                      currencyFormatter.format(
                        product.price,
                      ),
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(
                    width: 8,
                  ),

// --------------------------------------------------
// Edit Icon
// --------------------------------------------------

                  const Icon(
                    Icons.edit_outlined,
                    size: 18,
                    color: AppColors.textHint,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

// ============================================================
// Stock Badge
// ============================================================

  Widget _buildStockBadge(
    Product product,
    bool isLowStock,
  ) {
    final backgroundColor = isLowStock
        ? Colors.orange.withValues(
            alpha: 0.1,
          )
        : Colors.green.withValues(
            alpha: 0.1,
          );

    final textColor = isLowStock ? AppColors.warning : AppColors.success;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        AppStrings.categoryProductPieces(product.quantity),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

// ============================================================
// Empty Products
// ============================================================

  Widget _buildEmptyProducts({
    required bool isSearching,
  }) {
    if (isSearching) {
      return AppEmptyState(
        icon: Icons.search_off_rounded,
        title: AppStrings.categoryProductsNoResults,
        message: AppStrings.categoryProductsNoMatch(_searchQuery),
        action: TextButton.icon(
          onPressed: _clearSearch,
          icon: const Icon(
            Icons.clear_rounded,
          ),
          label: const Text(
            AppStrings.clearSearch,
          ),
        ),
      );
    }

    return const AppEmptyState(
      icon: Icons.inventory_2_outlined,
      title: AppStrings.categoryProductsEmptyTitle,
      message: AppStrings.categoryProductsEmptyHint,
    );
  }
}

// ============================================================================
// Summary Card
// ============================================================================

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(
                  10,
                ),
              ),
              child: Icon(
                icon,
                size: 20,
                color: color,
              ),
            ),
            const SizedBox(
              width: 12,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textHint,
                  ),
                ),
                const SizedBox(
                  height: 2,
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
