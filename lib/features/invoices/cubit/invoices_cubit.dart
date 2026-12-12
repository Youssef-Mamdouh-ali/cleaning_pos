import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/invoice.dart';
import '../../../data/repositories/invoice_repository.dart';
import 'invoices_state.dart';

class InvoicesCubit extends Cubit<InvoicesState> {
  final InvoiceRepository _repository;

  InvoicesCubit({
    required InvoiceRepository repository,
  })  : _repository = repository,
        super(const InvoicesState()) {
    loadInvoices();
  }

// ============================================================
// Load Invoices
// ============================================================

  Future<void> loadInvoices() async {
    await _loadInvoicesForFilter(
      state.currentFilter,
    );
  }

// ============================================================
// Refresh Invoices
// ============================================================

  Future<void> refreshInvoices() async {
    await _loadInvoicesForFilter(
      state.currentFilter,
    );
  }

// ============================================================
// Change Filter
// ============================================================

  Future<void> setFilter(InvoiceFilter filter) async {
    if (state.currentFilter == filter) {
      return;
    }

    emit(
      state.copyWith(
        currentFilter: filter,
        clearError: true,
      ),
    );

    await _loadInvoicesForFilter(filter);
  }

// ============================================================
// Load Invoices For Filter
// ============================================================

  Future<void> _loadInvoicesForFilter(
    InvoiceFilter filter,
  ) async {
    emit(
      state.copyWith(
        isLoading: true,
        clearError: true,
      ),
    );

    DateTime? from;
    DateTime? to;

    final now = DateTime.now();

    switch (filter) {
      case InvoiceFilter.all:
        from = null;
        to = null;
        break;

      case InvoiceFilter.today:
        from = DateTime(
          now.year,
          now.month,
          now.day,
        );

        to = from.add(
          const Duration(days: 1),
        );
        break;

      case InvoiceFilter.yesterday:
        to = DateTime(
          now.year,
          now.month,
          now.day,
        );

        from = to.subtract(
          const Duration(days: 1),
        );
        break;

      case InvoiceFilter.thisWeek:
        final today = DateTime(
          now.year,
          now.month,
          now.day,
        );

        from = today.subtract(
          Duration(days: today.weekday - 1),
        );

        to = from.add(
          const Duration(days: 7),
        );
        break;

      case InvoiceFilter.thisMonth:
        from = DateTime(
          now.year,
          now.month,
          1,
        );

        to = DateTime(
          now.year,
          now.month + 1,
          1,
        );
        break;
    }

    final result = await _repository.getAll(
      from: from,
      to: to,
    );

    if (result.isSuccess) {
      final invoices = result.dataOrNull ?? [];

      emit(
        state.copyWith(
          invoices: invoices,
          total: _calculateTotal(invoices),
          isLoading: false,
          clearError: true,
        ),
      );
    } else {
      emit(
        state.copyWith(
          invoices: const [],
          total: 0,
          isLoading: false,
          errorMessage: result.errorOrNull ?? AppStrings.invoicesLoadFailed,
        ),
      );
    }
  }

// ============================================================
// Calculate Total
// ============================================================

  double _calculateTotal(
    List<Invoice> invoices,
  ) {
    return invoices.fold(
      0.0,
      (sum, invoice) => sum + invoice.total,
    );
  }

// ============================================================
// Get Invoice Items
// ============================================================

  Future<List<InvoiceItem>> getInvoiceItems(
    int invoiceId,
  ) async {
    final result = await _repository.getItems(
      invoiceId,
    );

    return result.dataOrNull ?? [];
  }
}
