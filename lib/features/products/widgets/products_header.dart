import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/core/theme/app_colors.dart';
import 'package:MatrixPOS/core/widgets/count_chip.dart';
import 'package:MatrixPOS/core/widgets/page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import 'inactive_products_dialog.dart';

class ProductsHeader extends StatelessWidget {
  final int count;

  const ProductsHeader({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return PageHeader(
      icon: Icons.inventory_2_rounded,
      title: AppStrings.productsTitle,
      subtitle: AppStrings.productsSubtitle,
      actions: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            tooltip: AppStrings.productsInactiveTooltip,
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => InactiveProductsDialog(
                  productsCubit: context.read<ProductsCubit>(),
                ),
              );
            },
            icon: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.primary,
            ),
          ),
        ),
        CountChip(
          icon: Icons.inventory_2_outlined,
          count: count,
          label: AppStrings.productsUnit,
        ),
      ],
    );
  }
}