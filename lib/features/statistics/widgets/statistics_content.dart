import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/utils/formatters.dart';
import 'package:flutter/material.dart';

import '../../../data/models/statistics_summary.dart';
import 'sales_chart.dart';
import 'stat_card.dart';

class StatisticsContent extends StatelessWidget {
  final StatisticsSummary summary;

  const StatisticsContent({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final isProfit = s.netProfit >= 0;
    final profitColor = isProfit ? AppColors.success : AppColors.dangerStrong;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionTitle(AppStrings.statsSectionSales),
        const SizedBox(height: 14),
        StatCardGrid(cards: [
          StatCardData(
            title: AppStrings.statsSalesTotal,
            value: Formatters.money(s.salesTotal),
            subtitle: AppStrings.statsInvoices(s.salesInvoiceCount),
            icon: Icons.point_of_sale_rounded,
            color: AppColors.chartTeal,
          ),
          StatCardData(
            title: AppStrings.statsNetSales,
            value: Formatters.money(s.netSales),
            subtitle: AppStrings.statsNetSalesHint,
            icon: Icons.trending_up_rounded,
            color: AppColors.info,
          ),
          StatCardData(
            title: AppStrings.statsCollected,
            value: Formatters.money(s.collectedTotal),
            subtitle: AppStrings.statsCollectedHint,
            icon: Icons.payments_outlined,
            color: AppColors.chartPurple,
          ),
          StatCardData(
            title: AppStrings.statsDiscounts,
            value: Formatters.money(s.salesDiscounts),
            subtitle: AppStrings.statsDiscountsHint,
            icon: Icons.discount_outlined,
            color: AppColors.warning,
          ),
        ]),
        const SizedBox(height: 28),
        const _SectionTitle(AppStrings.statsSectionProfit),
        const SizedBox(height: 6),
        const Text(
          AppStrings.statsProfitNote,
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        StatCardGrid(cards: [
          StatCardData(
            title: AppStrings.statsNetProfit,
            value: Formatters.money(s.netProfit),
            subtitle: isProfit
                ? AppStrings.statsNetProfitPositive
                : AppStrings.statsNetProfitNegative,
            icon: isProfit
                ? Icons.account_balance_wallet_outlined
                : Icons.trending_down_rounded,
            color: profitColor,
            valueColor: profitColor,
          ),
          StatCardData(
            title: AppStrings.statsGrossProfit,
            value: Formatters.money(s.grossProfit),
            subtitle: AppStrings.statsGrossProfitHint,
            icon: Icons.show_chart_rounded,
            color: AppColors.info,
          ),
          StatCardData(
            title: AppStrings.statsCogs,
            value: Formatters.money(s.costOfGoodsSold),
            subtitle: AppStrings.statsCogsHint,
            icon: Icons.inventory_outlined,
            color: AppColors.chartAmber,
          ),
          StatCardData(
            title: AppStrings.statsReturnedCost,
            value: Formatters.money(s.returnedCost),
            subtitle: AppStrings.statsReturnedCostHint,
            icon: Icons.assignment_return_outlined,
            color: AppColors.chartPurple,
          ),
        ]),
        const SizedBox(height: 28),
        const _SectionTitle(AppStrings.statsSectionPurchases),
        const SizedBox(height: 14),
        StatCardGrid(cards: [
          StatCardData(
            title: AppStrings.statsPurchasesTotal,
            value: Formatters.money(s.purchasesTotal),
            subtitle: AppStrings.statsPurchaseInvoices(s.purchaseInvoiceCount),
            icon: Icons.shopping_bag_outlined,
            color: AppColors.chartSlate,
          ),
          StatCardData(
            title: AppStrings.statsReturnsTotal,
            value: Formatters.money(s.returnsTotal),
            subtitle: AppStrings.statsReturnsCount(s.returnCount),
            icon: Icons.assignment_return_outlined,
            color: AppColors.chartRose,
          ),
          StatCardData(
            title: AppStrings.statsExpenses,
            value: Formatters.money(s.expensesTotal),
            subtitle: AppStrings.statsExpensesHint,
            icon: Icons.receipt_long_outlined,
            color: AppColors.chartAmber,
          ),
        ]),
        const SizedBox(height: 28),
        const _SectionTitle(AppStrings.statsSectionInventory),
        const SizedBox(height: 14),
        StatCardGrid(cards: [
          StatCardData(
            title: AppStrings.statsActiveProducts,
            value: '${s.productCount}',
            subtitle: AppStrings.statsActiveProductsHint,
            icon: Icons.inventory_2_outlined,
            color: AppColors.chartTeal,
          ),
          StatCardData(
            title: AppStrings.statsLowStock,
            value: '${s.lowStockCount}',
            subtitle: AppStrings.statsLowStockHint,
            icon: Icons.warning_amber_rounded,
            color: AppColors.chartRose,
          ),
        ]),
        const SizedBox(height: 28),
        const _SectionTitle(AppStrings.statsSectionChart),
        const SizedBox(height: 14),
        SalesChart(allDays: s.dailySales),
        const SizedBox(height: 20),
        const _Note(),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w800,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warningBorder),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: AppColors.warningIcon),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              AppStrings.statsFooterNote,
              style: TextStyle(
                height: 1.6,
                fontSize: 12,
                color: AppColors.warningText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}