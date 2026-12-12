import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/data/models/product.dart';
import 'package:MatrixPOS/data/models/purchase_invoice.dart';
import 'package:MatrixPOS/features/products/cubit/products_cubit.dart';
import 'package:MatrixPOS/features/products/cubit/products_state.dart';
import 'package:MatrixPOS/features/purchases/cubit/purchases_cubit.dart';
import 'package:MatrixPOS/features/purchases/cubit/purchases_state.dart';
import 'package:MatrixPOS/services/printer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class PurchaseScreen extends StatefulWidget {
  const PurchaseScreen({super.key});

  @override
  State<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends State<PurchaseScreen> {
  final TextEditingController _searchController = TextEditingController();

  final FocusNode _searchFocusNode = FocusNode();

  final TextEditingController _discountController =
      TextEditingController(text: '0');

  final TextEditingController _paidController =
      TextEditingController(text: '0');

  final _currencyFormat = NumberFormat.currency(
    locale: 'ar_EG',
    symbol: AppStrings.currency,
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _searchFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    _searchController.dispose();
    _discountController.dispose();
    _paidController.dispose();

    super.dispose();
  }

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        title: const Row(
          children: [
            Icon(
              Icons.shopping_cart_rounded,
              color: AppColors.primary,
            ),
            SizedBox(width: 12),
            Text(
              AppStrings.appName,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20,
        ),
        child: BlocListener<PurchaseCubit, PurchaseState>(
          listener: (context, state) {
            if (state is PurchaseError) {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: AppColors.danger,
                  ),
                );
            }
          },
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Products

              Expanded(
                flex: 3,
                child: _buildProductsSection(context),
              ),

              const SizedBox(width: 20),

              // Invoice Summary

              Expanded(
                flex: 2,
                child: _buildInvoiceSection(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // Products Section
  // ============================================================

  Widget _buildProductsSection(BuildContext context) {
    return Column(
      children: [
        _buildSearchField(context),
        const SizedBox(height: 12),
        Expanded(
          child: BlocBuilder<ProductsCubit, ProductsState>(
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
                    textAlign: TextAlign.center,
                  ),
                );
              }

              if (state is ProductsLoaded) {
                final searchQuery = _searchController.text.trim();

                if (searchQuery.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.search_rounded,
                    title: AppStrings.purchasesStartSearch,
                    message: AppStrings.purchasesStartSearchHint,
                  );
                }

                if (state.products.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.inventory_2_outlined,
                    title: AppStrings.purchasesNoProducts,
                    message: AppStrings.purchasesNoMatch,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.only(
                    bottom: 10,
                  ),
                  itemCount: state.products.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final product = state.products[index];

                    return _buildProductCard(
                      context,
                      product,
                    );
                  },
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Search Field
  // ============================================================

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      autofocus: true,
      decoration: const InputDecoration(
        labelText: AppStrings.purchasesSearchLabel,
        hintText: AppStrings.purchasesSearchHint,
        prefixIcon: Icon(
          Icons.search_rounded,
        ),
      ),
      onChanged: (value) {
        context.read<ProductsCubit>().search(value);

        setState(() {});
      },
    );
  }

  // ============================================================
  // Product Card
  // ============================================================

  Widget _buildProductCard(
    BuildContext context,
    Product product,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.read<PurchaseCubit>().addProduct(product);
        },
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(
                  alpha: 0.1,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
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
                    AppStrings.purchasesStock(product.quantity),
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _currencyFormat.format(
                    product.costPrice,
                  ),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  AppStrings.purchasesCostPrice,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // Invoice Section
  // ============================================================

  Widget _buildInvoiceSection(BuildContext context) {
    return BlocBuilder<PurchaseCubit, PurchaseState>(
      builder: (context, state) {
        if (state is PurchaseLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final purchaseState =
            state is PurchaseLoaded ? state : PurchaseLoaded();

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildInvoiceHeader(
                context,
                purchaseState.items.length,
              ),
              const SizedBox(height: 16),
              Expanded(
                child: purchaseState.items.isEmpty
                    ? const AppEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: AppStrings.purchasesEmptyTitle,
                        message: AppStrings.purchasesEmptyHint,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(
                          bottom: 10,
                        ),
                        itemCount: purchaseState.items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = purchaseState.items[index];

                          return _buildInvoiceItem(
                            context,
                            item,
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              _buildInvoiceSummary(
                context,
                purchaseState,
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // Invoice Header
  // ============================================================

  Widget _buildInvoiceHeader(
    BuildContext context,
    int itemCount,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.scaffold,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              AppStrings.purchasesDetails,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(AppStrings.purchasesItemsCount(itemCount)),
          const SizedBox(width: 4),
          IconButton(
            tooltip: AppStrings.purchasesClearInvoice,
            onPressed: itemCount == 0
                ? null
                : () {
                    context.read<PurchaseCubit>().clearCart();
                  },
            icon: const Icon(
              Icons.clear_all_rounded,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Invoice Item
  // ============================================================

  Widget _buildInvoiceItem(
    BuildContext context,
    PurchaseInvoiceItem item,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.scaffold,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.1,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  size: 20,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              IconButton(
                tooltip: AppStrings.delete,
                onPressed: () {
                  context.read<PurchaseCubit>().removeProduct(item.productId);
                },
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextFormField(
                  key: ValueKey(
                    'cost_${item.productId}_${item.unitCost}',
                  ),
                  initialValue: item.unitCost.toStringAsFixed(2),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: AppStrings.purchasesCostPrice,
                    prefixIcon: Icon(
                      Icons.attach_money_rounded,
                    ),
                  ),
                  onFieldSubmitted: (value) {
                    final cost = double.tryParse(value);

                    if (cost == null) {
                      return;
                    }

                    context.read<PurchaseCubit>().updateUnitCost(
                          item.productId,
                          cost,
                        );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 1,
                child: TextFormField(
                  key: ValueKey(
                    'quantity_${item.productId}_${item.quantity}',
                  ),
                  initialValue: item.quantity.toString(),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: AppStrings.quantity,
                    prefixIcon: Icon(
                      Icons.numbers_rounded,
                    ),
                  ),
                  onFieldSubmitted: (value) {
                    final quantity = int.tryParse(value);

                    if (quantity == null) {
                      return;
                    }

                    context.read<PurchaseCubit>().updateQuantity(
                          item.productId,
                          quantity,
                        );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      AppStrings.total,
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _currencyFormat.format(item.subtotal),
                      textAlign: TextAlign.end,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Invoice Summary
  // ============================================================

  Widget _buildInvoiceSummary(
    BuildContext context,
    PurchaseLoaded state,
  ) {
    final discount = double.tryParse(_discountController.text) ?? 0;

    final paid = double.tryParse(_paidController.text) ?? 0;

    final total = state.subtotal - discount;
    final remaining = total - paid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _discountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: AppStrings.discount,
                  suffixText: AppStrings.currency,
                  prefixIcon: Icon(
                    Icons.discount_outlined,
                  ),
                ),
                onChanged: (_) {
                  setState(() {});
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _paidController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: AppStrings.paid,
                  suffixText: AppStrings.currency,
                  prefixIcon: Icon(
                    Icons.payments_outlined,
                  ),
                ),
                onChanged: (_) {
                  setState(() {});
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _buildSummaryRow(
          context,
          title: AppStrings.purchasesSubtotal,
          value: _currencyFormat.format(state.subtotal),
        ),
        const SizedBox(height: 8),
        _buildSummaryRow(
          context,
          title: AppStrings.discount,
          value: _currencyFormat.format(discount),
        ),
        const SizedBox(height: 8),
        const Divider(),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text(
              AppStrings.total,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              _currencyFormat.format(total),
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _buildSummaryRow(
          context,
          title: AppStrings.paid,
          value: _currencyFormat.format(paid),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Text(
              AppStrings.remaining,
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              _currencyFormat.format(remaining),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: remaining > 0 ? AppColors.danger : AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: state.items.isEmpty
                ? null
                : () async {
                    final discount = double.tryParse(
                          _discountController.text,
                        ) ??
                        0;

                    final paid = double.tryParse(
                          _paidController.text,
                        ) ??
                        0;

                    final invoice =
                        await context.read<PurchaseCubit>().savePurchaseInvoice(
                              discount: discount,
                              paidAmount: paid,
                            );

                    if (!context.mounted) {
                      return;
                    }

                    if (invoice == null) {
                      return;
                    }

                    _discountController.text = '0';
                    _paidController.text = '0';

                    await _showPurchaseSuccessDialog(
                      context,
                      invoice,
                    );
                  },
            icon: const Icon(Icons.save_rounded),
            label: const Text(
              AppStrings.purchasesSave,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Summary Row
  // ============================================================

  Widget _buildSummaryRow(
    BuildContext context, {
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Text(title),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // Success Dialog
  // ============================================================

  Future<void> _showPurchaseSuccessDialog(
    BuildContext context,
    PurchaseInvoice invoice,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            AppStrings.purchasesSavedTitle,
            textAlign: TextAlign.center,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                size: 60,
                color: AppColors.primary,
              ),
              const SizedBox(height: 12),
              const Text(
                AppStrings.purchasesSavedMessage,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.invoiceNumberLabel(invoice.invoiceNumber),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text(AppStrings.purchasesNewInvoice),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  await PrinterService.instance.generateAndPrintPurchaseInvoice(
                    invoice,
                  );

                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                } catch (e) {
                  if (!dialogContext.mounted) {
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        AppStrings.printError(e),
                      ),
                      backgroundColor: AppColors.danger,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.print),
              label: const Text(AppStrings.print),
            ),
          ],
        );
      },
    );
  }
}
