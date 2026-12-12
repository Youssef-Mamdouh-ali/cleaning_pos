import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/features/sales_returns/cubit/sales_returns_cubit.dart';
import 'package:MatrixPOS/features/sales_returns/cubit/sales_returns_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../data/models/sales_return.dart';
import '../../../services/printer_service.dart';

class SalesReturnsScreen extends StatefulWidget {
  const SalesReturnsScreen({super.key});

  @override
  State<SalesReturnsScreen> createState() => _SalesReturnsScreenState();
}

class _SalesReturnsScreenState extends State<SalesReturnsScreen> {
  final TextEditingController _barcodeController = TextEditingController();

  final TextEditingController _invoiceController = TextEditingController();

  final FocusNode _barcodeFocusNode = FocusNode();

  final _currencyFormat = NumberFormat.currency(
    locale: 'ar_EG',
    symbol: AppStrings.currency,
    decimalDigits: 2,
  );

  String? _selectedReason;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _barcodeFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _invoiceController.dispose();
    _barcodeFocusNode.dispose();

    super.dispose();
  }

// ============================================================
// Barcode
// ============================================================

  Future<void> _onBarcodeSubmitted(BuildContext context, String value) async {
    final cubit = context.read<SalesReturnCubit>();

    _barcodeController.clear();
    await cubit.addByBarcode(value);

    if (!mounted) return;
    _barcodeFocusNode.requestFocus();
  }

// ============================================================
// Save Return
// ============================================================

  Future<void> _saveReturn(
    BuildContext context,
  ) async {
    final invoiceText = _invoiceController.text.trim();

    int? originalInvoiceId;

    if (invoiceText.isNotEmpty) {
      originalInvoiceId = int.tryParse(invoiceText);

      if (originalInvoiceId == null) {
        _showMessage(
          context,
          AppStrings.returnsInvalidInvoice,
        );

        return;
      }
    }

    final cubit = context.read<SalesReturnCubit>();

    final salesReturn = await cubit.saveReturn(
      originalInvoiceNumber: _invoiceController.text,
      reason: _selectedReason,
    );

    if (!context.mounted) return;

    if (salesReturn == null) {
      return;
    }

    _invoiceController.clear();

    setState(() {
      _selectedReason = null;
    });

    await _showSuccessDialog(
      context,
      salesReturn,
    );

    if (!context.mounted) return;

    _barcodeFocusNode.requestFocus();
  }

// ============================================================
// Success Dialog
// ============================================================

  Future<void> _showSuccessDialog(
    BuildContext context,
    SalesReturn salesReturn,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            AppStrings.returnsSavedTitle,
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
                AppStrings.returnsSavedMessage,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                AppStrings.returnNumberLabel(salesReturn.returnNumber),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            // ==================================================
            // New Return
            // ==================================================

            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                AppStrings.returnsNew,
              ),
            ),

            // ==================================================
            // Print
            // ==================================================

            ElevatedButton.icon(
              onPressed: () async {
                try {
                  await PrinterService.instance.generateAndPrintSalesReturn(
                    salesReturn,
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
              icon: const Icon(
                Icons.print,
              ),
              label: const Text(
                AppStrings.print,
              ),
            ),
          ],
        );
      },
    );
  }

// ============================================================
// Clear
// ============================================================

  void _clearReturn() {
    context.read<SalesReturnCubit>().clear();

    _invoiceController.clear();

    setState(() {
      _selectedReason = null;
    });

    _barcodeController.clear();
    _barcodeFocusNode.requestFocus();
  }

// ============================================================
// Message
// ============================================================

  void _showMessage(
    BuildContext context,
    String message,
  ) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.right,
          ),
        ),
      );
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
              Icons.assignment_return_rounded,
              color: AppColors.primary,
            ),
            SizedBox(width: 12),
            Text(
              AppStrings.navSalesReturns,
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
        child: BlocBuilder<SalesReturnCubit, SalesReturnState>(
          builder: (context, state) {
            if (state is SalesReturnLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final items = state is SalesReturnLoaded ? state.items : const [];

            final total = state is SalesReturnLoaded ? state.total : 0.0;

            final errorMessage =
                state is SalesReturnLoaded ? state.errorMessage : null;

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
// ==================================================
// Return Items
// ==================================================

                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _buildBarcodeField(context),
                      const SizedBox(height: 12),
                      if (errorMessage != null) _buildErrorBanner(errorMessage),
                      if (errorMessage != null) const SizedBox(height: 12),
                      _buildItemsHeader(
                        context,
                        items.length,
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: items.isEmpty
                            ? const AppEmptyState(
                                icon: Icons.assignment_return_outlined,
                                title: AppStrings.returnsEmptyTitle,
                                message: AppStrings.returnsEmptyHint,
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                itemCount: items.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 8),
                                itemBuilder: (
                                  context,
                                  index,
                                ) {
                                  final item = items[index];

                                  return _buildReturnItem(
                                    context,
                                    item,
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20),

// ==================================================
// Return Summary
// ==================================================

                Expanded(
                  flex: 2,
                  child: _buildSummaryPanel(
                    context,
                    itemCount: items.length,
                    total: total,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

// ============================================================
// Barcode Field
// ============================================================

  Widget _buildBarcodeField(
    BuildContext context,
  ) {
    return TextField(
      controller: _barcodeController,
      focusNode: _barcodeFocusNode,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: AppStrings.returnsBarcodeLabel,
        hintText: AppStrings.returnsBarcodeHint,
        prefixIcon: const Icon(
          Icons.qr_code_scanner_rounded,
        ),
        suffixIcon: IconButton(
          onPressed: () {
            _onBarcodeSubmitted(
              context,
              _barcodeController.text,
            );
          },
          icon: const Icon(
            Icons.search_rounded,
          ),
        ),
      ),
      onSubmitted: (value) {
        _onBarcodeSubmitted(
          context,
          value,
        );
      },
    );
  }

// ============================================================
// Items Header
// ============================================================

  Widget _buildItemsHeader(
    BuildContext context,
    int itemCount,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.assignment_return_outlined,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              AppStrings.returnsItemsTitle,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            AppStrings.returnsItemsCount(itemCount),
            style: const TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// Return Item
// ============================================================

  Widget _buildReturnItem(
    BuildContext context,
    dynamic item,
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
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.primary,
            ),
          ),

          const SizedBox(width: 12),

// ======================================================
// Product Info
// ======================================================

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  _currencyFormat.format(item.unitPrice),
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

// ======================================================
// Quantity
// ======================================================

          Row(
            children: [
              IconButton(
                tooltip: AppStrings.posDecrease,
                onPressed: () {
                  context
                      .read<SalesReturnCubit>()
                      .decreaseQuantity(item.productId);
                },
                icon: const Icon(
                  Icons.remove_circle_outline,
                ),
              ),
              Container(
                constraints: const BoxConstraints(
                  minWidth: 32,
                ),
                alignment: Alignment.center,
                child: Text(
                  '${item.quantity}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
              IconButton(
                tooltip: AppStrings.posIncrease,
                onPressed: () {
                  context
                      .read<SalesReturnCubit>()
                      .increaseQuantity(item.productId);
                },
                icon: const Icon(
                  Icons.add_circle_outline,
                ),
              ),
            ],
          ),

          const SizedBox(width: 8),

// ======================================================
// Subtotal
// ======================================================

          SizedBox(
            width: 100,
            child: Text(
              _currencyFormat.format(item.subtotal),
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

// ======================================================
// Remove
// ======================================================

          IconButton(
            tooltip: AppStrings.delete,
            onPressed: () {
              context.read<SalesReturnCubit>().removeItem(item.productId);
            },
            icon: const Icon(
              Icons.delete_outline,
              color: AppColors.danger,
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// Summary Panel
// ============================================================

  Widget _buildSummaryPanel(
    BuildContext context, {
    required int itemCount,
    required double total,
  }) {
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
          const Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                color: AppColors.primary,
              ),
              SizedBox(width: 10),
              Text(
                AppStrings.returnsInfo,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

// ======================================================
// Original Invoice
// ======================================================

          const Text(
            AppStrings.returnsOriginalInvoice,
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          TextField(
            controller: _invoiceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: AppStrings.optional,
              prefixIcon: Icon(
                Icons.receipt_outlined,
              ),
            ),
          ),

          const SizedBox(height: 20),

// ======================================================
// Reason
// ======================================================

          const Text(
            AppStrings.returnsReason,
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            initialValue: _selectedReason,
            decoration: const InputDecoration(
              hintText: AppStrings.returnsChooseReason,
              prefixIcon: Icon(
                Icons.help_outline_rounded,
              ),
            ),
            items: AppStrings.returnReasons.map((reason) {
              return DropdownMenuItem(
                value: reason,
                child: Text(reason),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                _selectedReason = value;
              });
            },
          ),

          const SizedBox(height: 30),

          const Divider(),

          const SizedBox(height: 20),

// ======================================================
// Item Count
// ======================================================

          Row(
            children: [
              const Text(
                AppStrings.returnsItemsCountLabel,
              ),
              const Spacer(),
              Text(
                '$itemCount',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

// ======================================================
// Total
// ======================================================

          Row(
            children: [
              const Text(
                AppStrings.returnsTotal,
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

          const Spacer(),

// ======================================================
// Clear
// ======================================================

          OutlinedButton.icon(
            onPressed: itemCount == 0 ? null : _clearReturn,
            icon: const Icon(
              Icons.clear_all_rounded,
            ),
            label: const Text(
              AppStrings.clear,
            ),
          ),

          const SizedBox(height: 10),

// ======================================================
// Save
// ======================================================

          SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: itemCount == 0
                  ? null
                  : () {
                      _saveReturn(context);
                    },
              icon: const Icon(
                Icons.assignment_return_rounded,
              ),
              label: const Text(
                AppStrings.returnsSave,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

// ============================================================
// Error Banner
// ============================================================

  Widget _buildErrorBanner(
    String message,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: AppColors.danger.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: AppColors.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.danger,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
