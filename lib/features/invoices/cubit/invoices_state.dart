import 'package:MatrixPOS/core/constants/app_strings.dart';

import '../../../data/models/invoice.dart';

enum InvoiceFilter {
  all,
  today,
  yesterday,
  thisWeek,
  thisMonth,
}

class InvoicesState {
  final List<Invoice> invoices;
  final double total;
  final bool isLoading;
  final String? errorMessage;
  final InvoiceFilter currentFilter;

  const InvoicesState({
    this.invoices = const [],
    this.total = 0,
    this.isLoading = false,
    this.errorMessage,
    this.currentFilter = InvoiceFilter.all,
  });

  String get filterTitle {
    switch (currentFilter) {
      case InvoiceFilter.all:
        return AppStrings.filterAll;

      case InvoiceFilter.today:
        return AppStrings.filterToday;

      case InvoiceFilter.yesterday:
        return AppStrings.filterYesterday;

      case InvoiceFilter.thisWeek:
        return AppStrings.filterThisWeek;

      case InvoiceFilter.thisMonth:
        return AppStrings.filterThisMonth;
    }
  }

  InvoicesState copyWith({
    List<Invoice>? invoices,
    double? total,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    InvoiceFilter? currentFilter,
  }) {
    return InvoicesState(
      invoices: invoices ?? this.invoices,
      total: total ?? this.total,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      currentFilter: currentFilter ?? this.currentFilter,
    );
  }
}
