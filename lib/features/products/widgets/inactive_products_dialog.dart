import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';
import '../cubit/inactiveProductsCubit/inactive_products_cubit.dart';
import '../cubit/products_cubit.dart';

class InactiveProductsDialog extends StatelessWidget {
  final ProductsCubit productsCubit;

  const InactiveProductsDialog({
    super.key,
    required this.productsCubit,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InactiveProductsCubit(
        repository: ProductRepository(),
      ),
      child: _InactiveProductsDialogContent(
        productsCubit: productsCubit,
      ),
    );
  }
}

// ==================================================================
// Dialog Content
// ==================================================================

class _InactiveProductsDialogContent extends StatelessWidget {
  final ProductsCubit productsCubit;

  const _InactiveProductsDialogContent({
    required this.productsCubit,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(
        horizontal: 40,
        vertical: 40,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 900,
          maxHeight: 650,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
// ========================================================
// Header
// ========================================================

              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(
                        alpha: 0.1,
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.inventory_2_outlined,
                      color: AppColors.primary,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.inactiveTitle,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          AppStrings.inactiveSubtitle,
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
                      Navigator.of(context).pop();
                    },
                    tooltip: AppStrings.close,
                    icon: const Icon(
                      Icons.close_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const Divider(
                height: 1,
                color: AppColors.border,
              ),

              const SizedBox(height: 16),

// ========================================================
// Content
// ========================================================

              Expanded(
                child:
                    BlocBuilder<InactiveProductsCubit, InactiveProductsState>(
                  builder: (context, state) {
// ==================================================
// Loading
// ==================================================

                    if (state is InactiveProductsLoading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }

// ==================================================
// Error
// ==================================================

                    if (state is InactiveProductsError) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              size: 48,
                              color: AppColors.danger,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              state.message,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.danger,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                context
                                    .read<InactiveProductsCubit>()
                                    .loadInactiveProducts();
                              },
                              icon: const Icon(
                                Icons.refresh_rounded,
                              ),
                              label: const Text(
                                AppStrings.retry,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

// ==================================================
// Loaded
// ==================================================

                    if (state is InactiveProductsLoaded) {
                      if (state.products.isEmpty) {
                        return _buildEmptyState();
                      }

                      return _buildProductsList(
                        context,
                        state.products,
                      );
                    }

// ==================================================
// Initial
// ==================================================

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

// ================================================================
// Products List
// ================================================================

  Widget _buildProductsList(
    BuildContext context,
    List<Product> products,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          vertical: 8,
        ),
        itemCount: products.length,
        separatorBuilder: (_, __) {
          return const Divider(
            height: 1,
            color: AppColors.border,
          );
        },
        itemBuilder: (context, index) {
          final product = products[index];

          return _InactiveProductItem(
            product: product,
            onRestore: () => _restoreProduct(
              context,
              product,
            ),
          );
        },
      ),
    );
  }

// ================================================================
// Restore Product
// ================================================================

  Future<void> _restoreProduct(
    BuildContext context,
    Product product,
  ) async {
    if (product.id == null) {
      return;
    }

// ------------------------------------------------------------
// Restore product in database
// ------------------------------------------------------------

    final restored =
        await context.read<InactiveProductsCubit>().restoreProduct(product.id!);

    if (!context.mounted || !restored) {
      return;
    }

// ------------------------------------------------------------
// Refresh main products list
// ------------------------------------------------------------

    await productsCubit.loadProducts();

    if (!context.mounted) {
      return;
    }

// ------------------------------------------------------------
// Success message
// ------------------------------------------------------------

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppStrings.inactiveRestored(product.name),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

// ================================================================
// Empty State
// ================================================================

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 60,
            color: AppColors.textHint,
          ),
          SizedBox(height: 16),
          Text(
            AppStrings.inactiveEmptyTitle,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            AppStrings.inactiveEmptyHint,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

// ==================================================================
// Inactive Product Item
// ==================================================================

class _InactiveProductItem extends StatelessWidget {
  final Product product;
  final VoidCallback onRestore;

  const _InactiveProductItem({
    required this.product,
    required this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        children: [
// ----------------------------------------------------------
// Product Icon
// ----------------------------------------------------------

          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.textSecondary,
              size: 22,
            ),
          ),

          const SizedBox(width: 14),

// ----------------------------------------------------------
// Product Info
// ----------------------------------------------------------

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  product.barcode.isEmpty
                      ? AppStrings.inactiveNoBarcode
                      : AppStrings.barcodeLabel(product.barcode),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

// ----------------------------------------------------------
// Price
// ----------------------------------------------------------

          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.price.toStringAsFixed(2)} ${AppStrings.currency}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.quantityLabel(product.quantity),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          const SizedBox(width: 20),

// ----------------------------------------------------------
// Restore Button
// ----------------------------------------------------------

          OutlinedButton.icon(
            onPressed: onRestore,
            icon: const Icon(
              Icons.restore_rounded,
              size: 18,
            ),
            label: const Text(
              AppStrings.restore,
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(
                color: AppColors.primary.withValues(
                  alpha: 0.4,
                ),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
