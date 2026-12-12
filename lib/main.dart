import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/errors/error_logger.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/invoice_repository.dart';
import 'data/repositories/product_repository.dart';
import 'data/repositories/purchase_repository.dart';
import 'data/repositories/sales_return_repository.dart';
import 'features/categories/cubit/categories_cubit.dart';
import 'features/invoices/cubit/invoices_cubit.dart';
import 'features/pos/cubit/pos_cubit.dart';
import 'features/products/cubit/products_cubit.dart';
import 'features/purchases/cubit/purchases_cubit.dart';
import 'features/sales_returns/cubit/sales_returns_cubit.dart';
import 'layout_screen.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        ErrorLogger.log(
          details.exception,
          stack: details.stack,
          context: 'FlutterError',
        );
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        ErrorLogger.log(error, stack: stack, context: 'PlatformDispatcher');
        return true;
      };

      runApp(const MatrixPOS());
    },
    (error, stack) =>
        ErrorLogger.log(error, stack: stack, context: 'runZonedGuarded'),
  );
}

class MatrixPOS extends StatelessWidget {
  const MatrixPOS({super.key});

  @override
  Widget build(BuildContext context) {
    final productRepository = ProductRepository();
    final invoiceRepository = InvoiceRepository();
    final categoryRepository = CategoryRepository();
    final purchaseRepository = PurchaseRepository();
    final salesReturnRepository = SalesReturnRepository();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => ProductsCubit(
            repository: productRepository,
          ),
        ),
        BlocProvider(
          create: (context) => SalesReturnCubit(
            repository: salesReturnRepository,
            productRepository: productRepository,
            invoiceRepository: invoiceRepository,
            productsCubit: context.read<ProductsCubit>(),
          ),
        ),
        BlocProvider(
          create: (context) => PurchaseCubit(
            repository: purchaseRepository,
            productsCubit: context.read<ProductsCubit>(),
          ),
        ),
        BlocProvider(
          create: (_) => CategoriesCubit(
            repository: categoryRepository,
          ),
        ),
        BlocProvider(
          create: (_) => PosCubit(
            productRepository: productRepository,
            invoiceRepository: invoiceRepository,
          ),
        ),
        BlocProvider(
          create: (_) => InvoicesCubit(
            repository: invoiceRepository,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'MatrixPOS',
        debugShowCheckedModeBanner: false,
        locale: const Locale(
          'ar',
          'EG',
        ),
        supportedLocales: const [
          Locale(
            'ar',
            'EG',
          ),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        theme: AppTheme.light,
        home: const LayoutScreen(),
      ),
    );
  }
}
