import 'package:flutter/material.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_colors.dart';
import 'features/categories/views/categories_screen.dart';
import 'features/invoices/views/invoices_screen.dart';
import 'features/pos/views/pos_screen.dart';
import 'features/products/views/products_screen.dart';
import 'features/purchases/views/purchases_screen.dart';
import 'features/sales_returns/views/sales_return_screen.dart';
import 'features/settings/view/settings_screen.dart';
import 'features/statistics/statistics_screen.dart';

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  int _selectedIndex = 0;

  static const int _settingsIndex = 7;

  final List<Widget> _screens = const [
    PosScreen(),
    PurchaseScreen(),
    SalesReturnsScreen(),
    ProductsScreen(),
    CategoriesScreen(),
    InvoicesScreen(),
    StatisticsScreen(),
    SettingsScreen(),
  ];

  void _changeScreen(int index) {
    if (index < 0 || index >= _screens.length) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.scaffold,
        body: Row(
          children: [
            _buildSidebar(),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: KeyedSubtree(
                  key: ValueKey(_selectedIndex),
                  child: _screens[_selectedIndex],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 250,
      decoration:const BoxDecoration(
        color: AppColors.surface,
        border:  Border(
          left: BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
        boxShadow:  [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 20,
            offset: Offset(-5, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildHeader(),
          const SizedBox(height: 25),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(AppStrings.navOperations),
                  const SizedBox(height: 8),
                  _buildNavigationItem(
                    index: 0,
                    icon: Icons.point_of_sale_outlined,
                    selectedIcon: Icons.point_of_sale,
                    title: AppStrings.navSales,
                  ),
                  _buildNavigationItem(
                    index: 1,
                    icon: Icons.shopping_bag_outlined,
                    selectedIcon: Icons.shopping_bag,
                    title: AppStrings.navPurchases,
                  ),
                  _buildNavigationItem(
                    index: 2,
                    icon: Icons.assignment_return_outlined,
                    selectedIcon: Icons.assignment_return,
                    title: AppStrings.navSalesReturns,
                  ),
                  const SizedBox(height: 28),
                  _buildSectionTitle(AppStrings.navManagement),
                  const SizedBox(height: 8),
                  _buildNavigationItem(
                    index: 3,
                    icon: Icons.inventory_2_outlined,
                    selectedIcon: Icons.inventory_2,
                    title: AppStrings.navProducts,
                  ),
                  _buildNavigationItem(
                    index: 4,
                    icon: Icons.category_outlined,
                    selectedIcon: Icons.category,
                    title: AppStrings.navCategories,
                  ),
                  _buildNavigationItem(
                    index: 5,
                    icon: Icons.receipt_long_outlined,
                    selectedIcon: Icons.receipt_long,
                    title: AppStrings.navInvoices,
                  ),
                  _buildNavigationItem(
                    index: 6,
                    icon: Icons.analytics_outlined,
                    selectedIcon: Icons.analytics_rounded,
                    title: AppStrings.navStatistics,
                  ),
                ],
              ),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.storefront_rounded,
              color: AppColors.textOnPrimary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'MATRIX',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.primary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'POS',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textHint,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.textHint,
        ),
      ),
    );
  }

  Widget _buildNavigationItem({
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String title,
  }) {
    final bool isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _changeScreen(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.10)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 4,
                  height: isSelected ? 26 : 0,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                SizedBox(width: isSelected ? 10 : 14),
                Icon(
                  isSelected ? selectedIcon : icon,
                  size: 21,
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: isSelected ? 1 : 0,
                  child: const Icon(
                    Icons.chevron_left_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    final bool isSettingsSelected = _selectedIndex == _settingsIndex;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 20),
      child: Column(
        children: [
          const Divider(
            color: AppColors.border,
            height: 1,
          ),
          const SizedBox(height: 10),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _changeScreen(_settingsIndex),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: isSettingsSelected
                      ? AppColors.primary.withValues(alpha: 0.10)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSettingsSelected
                          ? Icons.settings_rounded
                          : Icons.settings_outlined,
                      size: 21,
                      color: isSettingsSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        AppStrings.navSettings,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSettingsSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSettingsSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isSettingsSelected ? 1 : 0,
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'MatrixPOS v1.0.0',
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}
