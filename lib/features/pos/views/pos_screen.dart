import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:MatrixPOS/data/models/invoice.dart';
import 'package:MatrixPOS/features/invoices/cubit/invoices_cubit.dart';
import 'package:MatrixPOS/features/pos/cubit/pos_cubit.dart';
import 'package:MatrixPOS/features/pos/cubit/pos_state.dart';
import 'package:MatrixPOS/features/pos/widgets/cart_header.dart';
import 'package:MatrixPOS/features/pos/widgets/cart_item_tile.dart';
import 'package:MatrixPOS/services/printer_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../widgets/barcode_scan_field.dart';
import '../widgets/cart_error_banner.dart';
import '../widgets/order_summary_panel.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final TextEditingController _barcodeController = TextEditingController();

  final FocusNode _barcodeFocusNode = FocusNode();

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
        _barcodeFocusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _barcodeController.dispose();
    _barcodeFocusNode.dispose();

    super.dispose();
  }

// ============================================================
// Barcode
// ============================================================

  Future<void> _onBarcodeSubmitted(
    BuildContext context,
    String value,
  ) async {
    final cubit = context.read<PosCubit>();

    _barcodeController.clear();

    await cubit.handleBarcodeScanned(value);

    if (!mounted) return;

    _barcodeFocusNode.requestFocus();
  }

// ============================================================
// Checkout
// ============================================================

  Future<void> _onCheckout(
    BuildContext context,
  ) async {
    final cubit = context.read<PosCubit>();

    final invoice = await cubit.checkout();

    if (!context.mounted) return;

    if (invoice == null) {
      _barcodeFocusNode.requestFocus();
      return;
    }

// ========================================================
// Refresh Invoices
// ========================================================

    await context.read<InvoicesCubit>().refreshInvoices();

    if (!context.mounted) return;

    await _showCheckoutSuccessDialog(
      context,
      invoice,
    );

    if (!context.mounted) return;

    _barcodeFocusNode.requestFocus();
  }

// ============================================================
// Checkout Success Dialog
// ============================================================

  Future<void> _showCheckoutSuccessDialog(
    BuildContext context,
    Invoice invoice,
  ) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            AppStrings.posSaleDone,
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
                AppStrings.posInvoiceSaved,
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
              child: const Text(AppStrings.posNewSale),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  await PrinterService.instance
                      .generateAndPrintInvoice(invoice);

                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(AppStrings.printError(e)),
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
              Icons.storefront_rounded,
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
        child: BlocBuilder<PosCubit, PosState>(
          builder: (context, state) {
            if (state is! PosLoaded) {
              return const SizedBox.shrink();
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
// ==================================================
// Cart
// ==================================================

                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      BarcodeScanField(
                        controller: _barcodeController,
                        focusNode: _barcodeFocusNode,
                        onSubmitted: (value) {
                          _onBarcodeSubmitted(
                            context,
                            value,
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      if (state.errorMessage != null)
                        CartErrorBanner(
                          message: state.errorMessage!,
                        ),
                      const SizedBox(height: 16),
                      CartHeader(
                        itemCount: state.cartItems.length,
                        onClear: () {
                          context.read<PosCubit>().clearCart();

                          _barcodeFocusNode.requestFocus();
                        },
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: state.cartItems.isEmpty
                            ? const AppEmptyState(
                                icon: Icons.shopping_cart_outlined,
                                title: AppStrings.posCartEmpty,
                                message: AppStrings.posCartEmptyHint,
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.only(
                                  bottom: 10,
                                ),
                                itemCount: state.cartItems.length,
                                separatorBuilder: (_, __) => const SizedBox(
                                  height: 8,
                                ),
                                itemBuilder: (
                                  context,
                                  index,
                                ) {
                                  final item = state.cartItems[index];

                                  return CartItemTile(
                                    item: item,
                                    currencyFormat: _currencyFormat,
                                    onIncrement: () {
                                      context
                                          .read<PosCubit>()
                                          .incrementItem(index);
                                    },
                                    onDecrement: () {
                                      context.read<PosCubit>().updateQuantity(
                                            index,
                                            item.quantity - 1,
                                          );
                                    },
                                    onRemove: () {
                                      context.read<PosCubit>().removeItem(
                                            index,
                                          );
                                    },
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 20),

// ==================================================
// Order Summary
// ==================================================

                Expanded(
                  flex: 2,
                  child: OrderSummaryPanel(
                    itemCount: state.cartItems.length,
                    totalQuantity: state.totalQuantity,
                    total: state.total,
                    currencyFormat: _currencyFormat,
                    isCartEmpty: state.isCartEmpty || state.isProcessing,
                    onCheckout: () {
                      _onCheckout(context);
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
