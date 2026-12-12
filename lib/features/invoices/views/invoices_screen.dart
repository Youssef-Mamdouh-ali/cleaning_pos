import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/app_empty_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../cubit/invoices_cubit.dart';
import '../cubit/invoices_state.dart';
import '../widgets/invoice_details_dialog.dart';
import '../widgets/invoice_row.dart';

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'ar_EG',
      symbol: AppStrings.currency,
      decimalDigits: 2,
    );

    return Scaffold(
      backgroundColor: AppColors.scaffold,
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: BlocBuilder<InvoicesCubit, InvoicesState>(
          builder: (context, state) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
// ==================================================
// Header
// ==================================================

                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        color: AppColors.primary,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            AppStrings.invoicesTitle,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            AppStrings.invoicesCount(state.invoices.length),
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

// ==================================================
// Filter
// ==================================================

                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<InvoiceFilter>(
                      value: state.currentFilter,
                      isExpanded: true,
                      borderRadius: BorderRadius.circular(12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: InvoiceFilter.all,
                          child: Text(AppStrings.filterAll),
                        ),
                        DropdownMenuItem(
                          value: InvoiceFilter.today,
                          child: Text(AppStrings.filterToday),
                        ),
                        DropdownMenuItem(
                          value: InvoiceFilter.yesterday,
                          child: Text(AppStrings.filterYesterday),
                        ),
                        DropdownMenuItem(
                          value: InvoiceFilter.thisWeek,
                          child: Text(AppStrings.filterThisWeek),
                        ),
                        DropdownMenuItem(
                          value: InvoiceFilter.thisMonth,
                          child: Text(AppStrings.filterThisMonth),
                        ),
                      ],
                      onChanged: (filter) {
                        if (filter == null) return;

                        context.read<InvoicesCubit>().setFilter(filter);
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 16),

// ==================================================
// Total Sales
// ==================================================

                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.payments_outlined,
                          color: AppColors.success,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              AppStrings.invoicesTotalSales,
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              currencyFormat.format(state.total),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          state.filterTitle,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

// ==================================================
// Invoices List
// ==================================================

                Expanded(
                  child: state.isLoading
                      ? const Center(
                          child: CircularProgressIndicator(),
                        )
                      : state.errorMessage != null
                          ? Center(
                              child: Text(
                                state.errorMessage!,
                                style: const TextStyle(
                                  color: AppColors.danger,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            )
                          : state.invoices.isEmpty
                              ? const AppEmptyState(
                                  icon: Icons.receipt_long_outlined,
                                  title: AppStrings.invoicesEmptyTitle,
                                  message: AppStrings.invoicesEmptyMessage,
                                )
                              : Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  child: ListView.separated(
                                    itemCount: state.invoices.length,
                                    separatorBuilder: (_, __) => const SizedBox(
                                      height: 8,
                                    ),
                                    itemBuilder: (context, index) {
                                      final invoice = state.invoices[index];

                                      return InvoiceRow(
                                        invoice: invoice,
                                        onTap: () => showInvoiceDetailsDialog(
                                          context,
                                          invoice,
                                        ),
                                      );
                                    },
                                  ),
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
