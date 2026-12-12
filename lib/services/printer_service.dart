import 'package:MatrixPOS/core/constants/app_strings.dart';
import 'package:MatrixPOS/data/models/purchase_invoice.dart';
import 'package:MatrixPOS/data/models/sales_return.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../data/models/invoice.dart';

enum PrinterPaperSize {
  mm58,
  mm72,
}

class PrinterService {
  PrinterService._();

  static final PrinterService instance = PrinterService._();

  PrinterPaperSize paperSize = PrinterPaperSize.mm72;
  double shiftMm = 0;

  // Cached printer for the current app session.
  Printer? _selectedPrinter;

  pw.Font? _regularFont;
  pw.Font? _boldFont;

  /// Load Fonts
  Future<void> _loadFonts() async {
    if (_regularFont != null && _boldFont != null) return;

    final regularData = await rootBundle.load(
      'assets/fonts/Cairo-Regular.ttf',
    );

    final boldData = await rootBundle.load(
      'assets/fonts/Cairo-Bold.ttf',
    );

    _regularFont = pw.Font.ttf(regularData);
    _boldFont = pw.Font.ttf(boldData);
  }

  /// Page Format

  PdfPageFormat get pageFormat {
    final bool is58 = paperSize == PrinterPaperSize.mm58;

    final double paperWidth = is58 ? 58 : 72;
    final double printableWidth = is58 ? 48 : 68;
    final double sideMargin = (paperWidth - printableWidth) / 2;

    final double leftMargin =
        (sideMargin - shiftMm).clamp(0.0, 20.0).toDouble();

    final double rightMargin =
        (sideMargin + shiftMm).clamp(0.0, 20.0).toDouble();

    return PdfPageFormat(
      paperWidth * PdfPageFormat.mm,
      250 * PdfPageFormat.mm,
      marginLeft: leftMargin * PdfPageFormat.mm,
      marginRight: rightMargin * PdfPageFormat.mm,
      marginTop: 3 * PdfPageFormat.mm,
      marginBottom: 3 * PdfPageFormat.mm,
    );
  }

  /// Printer Selection

  Future<Printer> _getPrinter() async {
    // Reuse the printer selected during this app session.
    if (_selectedPrinter != null && _selectedPrinter!.isAvailable) {
      return _selectedPrinter!;
    }

    final printers = await Printing.listPrinters();

    if (printers.isEmpty) {
      throw Exception(AppStrings.printerNotFound);
    }

    // Prefer the Windows default printer.
    for (final printer in printers) {
      if (printer.isDefault && printer.isAvailable) {
        _selectedPrinter = printer;
        return printer;
      }
    }

    // Otherwise use the first available printer.
    for (final printer in printers) {
      if (printer.isAvailable) {
        _selectedPrinter = printer;
        return printer;
      }
    }

    throw Exception(AppStrings.printerUnavailable);
  }

  // Optional: call this if you want to refresh the printer selection.
  void clearSelectedPrinter() {
    _selectedPrinter = null;
  }

  /// Direct Printing

  Future<void> _printPdfDirectly({
    required Uint8List pdfBytes,
    required String documentName,
  }) async {
    final printer = await _getPrinter();

    final result = await Printing.directPrintPdf(
      printer: printer,
      name: documentName,
      format: pageFormat,
      usePrinterSettings: true,
      onLayout: (format) async => pdfBytes,
    );

    if (!result) {
      throw Exception(AppStrings.printerSendFailed);
    }
  }

  /// SALES INVOICE PDF

  Future<Uint8List> generateInvoicePdf(Invoice invoice) async {
    await _loadFonts();

    final regularFont = _regularFont!;
    final boldFont = _boldFont!;
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        build: (context) => [
          _buildHeader(invoice, regularFont, boldFont),
          pw.SizedBox(height: 8),
          _buildInvoiceInfo(invoice, regularFont, boldFont),
          pw.SizedBox(height: 8),
          _buildItemsTable(invoice, regularFont, boldFont),
          pw.SizedBox(height: 10),
          _buildTotals(invoice, regularFont, boldFont),
          pw.SizedBox(height: 12),
          _buildFooter(regularFont, boldFont),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildHeader(
    Invoice invoice,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      children: [
        pw.SizedBox(height: 2),
        pw.Text(
          AppStrings.appName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: boldFont, fontSize: 16),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          AppStrings.pdfSalesInvoice,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: regularFont, fontSize: 11),
        ),
        pw.SizedBox(height: 6),
        pw.Divider(thickness: 0.7),
      ],
    );
  }

  pw.Widget _buildInvoiceInfo(
    Invoice invoice,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(
        horizontal: 1,
        vertical: 2,
      ),
      child: pw.Column(
        children: [
          _infoRow(
            AppStrings.pdfInvoiceNumber,
            invoice.invoiceNumber,
            regularFont,
            boldFont,
          ),
          pw.SizedBox(height: 5),
          _infoRow(
            AppStrings.date,
            _formatDate(invoice.date),
            regularFont,
            boldFont,
          ),
        ],
      ),
    );
  }

  pw.Widget _infoRow(
    String title,
    String value,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Row(
      children: [
        pw.Expanded(
          flex: 2,
          child: pw.Text(
            title,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(font: boldFont, fontSize: 9),
          ),
        ),
        pw.SizedBox(width: 5),
        pw.Expanded(
          flex: 3,
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.left,
            style: pw.TextStyle(font: regularFont, fontSize: 9),
          ),
        ),
      ],
    );
  }

  pw.Widget _buildItemsTable(
    Invoice invoice,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    final headers = [
      AppStrings.pdfProduct,
      AppStrings.pdfQuantity,
      AppStrings.price,
      AppStrings.total,
    ];

    final data = invoice.items.map((item) {
      return [
        item.productName,
        item.quantity.toString(),
        _formatMoney(item.unitPrice),
        _formatMoney(item.subtotal),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(font: boldFont, fontSize: 8),
      cellStyle: pw.TextStyle(font: regularFont, fontSize: 8),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.grey300,
      ),
      cellAlignment: pw.Alignment.center,
      headerAlignment: pw.Alignment.center,
      border: pw.TableBorder.all(
        width: 0.5,
        color: PdfColors.black,
      ),
      cellPadding: const pw.EdgeInsets.symmetric(
        horizontal: 1.5,
        vertical: 4,
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(2.8),
        1: const pw.FlexColumnWidth(0.9),
        2: const pw.FlexColumnWidth(1.2),
        3: const pw.FlexColumnWidth(1.4),
      },
    );
  }

  pw.Widget _buildTotals(
    Invoice invoice,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    final remaining = invoice.total - invoice.paidAmount;

    return pw.Column(
      children: [
        _totalRow(
          AppStrings.total,
          _formatMoney(invoice.total),
          regularFont,
          boldFont,
        ),
        if (invoice.discount > 0) ...[
          pw.SizedBox(height: 4),
          _totalRow(
            AppStrings.discount,
            _formatMoney(invoice.discount),
            regularFont,
            boldFont,
          ),
        ],
        pw.SizedBox(height: 4),
        _totalRow(
          AppStrings.paid,
          _formatMoney(invoice.paidAmount),
          regularFont,
          boldFont,
        ),
        pw.SizedBox(height: 4),
        _totalRow(
          AppStrings.remaining,
          _formatMoney(remaining),
          regularFont,
          boldFont,
        ),
        pw.SizedBox(height: 8),
        pw.Divider(thickness: 1),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              AppStrings.pdfInvoiceTotal,
              style: pw.TextStyle(font: boldFont, fontSize: 12),
            ),
            pw.Text(
              _formatMoney(invoice.total),
              style: pw.TextStyle(font: boldFont, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  /// PURCHASE INVOICE PDF

  Future<Uint8List> generatePurchaseInvoicePdf(
    PurchaseInvoice invoice,
  ) async {
    await _loadFonts();

    final regularFont = _regularFont!;
    final boldFont = _boldFont!;
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        build: (context) => [
          _buildPurchaseHeader(regularFont, boldFont),
          pw.SizedBox(height: 8),
          _buildPurchaseInvoiceInfo(invoice, regularFont, boldFont),
          pw.SizedBox(height: 8),
          _buildPurchaseItemsTable(invoice, regularFont, boldFont),
          pw.SizedBox(height: 10),
          _buildPurchaseTotals(invoice, regularFont, boldFont),
          pw.SizedBox(height: 12),
          _buildFooter(regularFont, boldFont),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildPurchaseHeader(
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      children: [
        pw.SizedBox(height: 2),
        pw.Text(
          AppStrings.appName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: boldFont, fontSize: 16),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          AppStrings.pdfPurchaseInvoice,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: regularFont, fontSize: 11),
        ),
        pw.SizedBox(height: 6),
        pw.Divider(thickness: 0.7),
      ],
    );
  }

  pw.Widget _buildPurchaseInvoiceInfo(
    PurchaseInvoice invoice,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(
        horizontal: 1,
        vertical: 2,
      ),
      child: pw.Column(
        children: [
          _infoRow(
            AppStrings.pdfInvoiceNumber,
            invoice.invoiceNumber,
            regularFont,
            boldFont,
          ),
          pw.SizedBox(height: 5),
          _infoRow(
            AppStrings.date,
            _formatDate(invoice.date),
            regularFont,
            boldFont,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildPurchaseItemsTable(
    PurchaseInvoice invoice,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    final headers = [
      AppStrings.pdfProduct,
      AppStrings.pdfQuantity,
      AppStrings.pdfCostPrice,
      AppStrings.total,
    ];

    final data = invoice.items.map((item) {
      return [
        item.productName,
        item.quantity.toString(),
        _formatMoney(item.unitCost),
        _formatMoney(item.subtotal),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(font: boldFont, fontSize: 8),
      cellStyle: pw.TextStyle(font: regularFont, fontSize: 8),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.grey300,
      ),
      cellAlignment: pw.Alignment.center,
      headerAlignment: pw.Alignment.center,
      border: pw.TableBorder.all(
        width: 0.5,
        color: PdfColors.black,
      ),
      cellPadding: const pw.EdgeInsets.symmetric(
        horizontal: 1.5,
        vertical: 4,
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(2.5),
        1: const pw.FlexColumnWidth(0.8),
        2: const pw.FlexColumnWidth(1.4),
        3: const pw.FlexColumnWidth(1.4),
      },
    );
  }

  pw.Widget _buildPurchaseTotals(
    PurchaseInvoice invoice,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    final subtotal = invoice.total + invoice.discount;
    final remaining = invoice.total - invoice.paidAmount;

    return pw.Column(
      children: [
        _totalRow(
          AppStrings.purchasesSubtotal,
          _formatMoney(subtotal),
          regularFont,
          boldFont,
        ),
        if (invoice.discount > 0) ...[
          pw.SizedBox(height: 4),
          _totalRow(
            AppStrings.discount,
            _formatMoney(invoice.discount),
            regularFont,
            boldFont,
          ),
        ],
        pw.SizedBox(height: 4),
        _totalRow(
          AppStrings.total,
          _formatMoney(invoice.total),
          regularFont,
          boldFont,
        ),
        pw.SizedBox(height: 4),
        _totalRow(
          AppStrings.paid,
          _formatMoney(invoice.paidAmount),
          regularFont,
          boldFont,
        ),
        pw.SizedBox(height: 4),
        _totalRow(
          AppStrings.remaining,
          _formatMoney(remaining),
          regularFont,
          boldFont,
        ),
        pw.SizedBox(height: 8),
        pw.Divider(thickness: 1),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              AppStrings.pdfInvoiceTotal,
              style: pw.TextStyle(font: boldFont, fontSize: 12),
            ),
            pw.Text(
              _formatMoney(invoice.total),
              style: pw.TextStyle(font: boldFont, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  /// SALES RETURN PDF

  Future<Uint8List> generateSalesReturnPdf(
    SalesReturn salesReturn,
  ) async {
    await _loadFonts();

    final regularFont = _regularFont!;
    final boldFont = _boldFont!;
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: pageFormat,
        textDirection: pw.TextDirection.rtl,
        theme: pw.ThemeData.withFont(
          base: regularFont,
          bold: boldFont,
        ),
        build: (context) => [
          _buildSalesReturnHeader(regularFont, boldFont),
          pw.SizedBox(height: 8),
          _buildSalesReturnInfo(salesReturn, regularFont, boldFont),
          pw.SizedBox(height: 8),
          _buildSalesReturnItemsTable(
            salesReturn,
            regularFont,
            boldFont,
          ),
          pw.SizedBox(height: 10),
          _buildSalesReturnTotals(
            salesReturn,
            regularFont,
            boldFont,
          ),
          pw.SizedBox(height: 12),
          _buildFooter(regularFont, boldFont),
        ],
      ),
    );

    return pdf.save();
  }

  pw.Widget _buildSalesReturnHeader(
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      children: [
        pw.SizedBox(height: 2),
        pw.Text(
          AppStrings.appName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: boldFont, fontSize: 16),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          AppStrings.pdfSalesReturn,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: regularFont, fontSize: 11),
        ),
        pw.SizedBox(height: 6),
        pw.Divider(thickness: 0.7),
      ],
    );
  }

  pw.Widget _buildSalesReturnInfo(
    SalesReturn salesReturn,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(
        horizontal: 1,
        vertical: 2,
      ),
      child: pw.Column(
        children: [
          _infoRow(
            AppStrings.pdfReturnNumber,
            salesReturn.returnNumber,
            regularFont,
            boldFont,
          ),
          pw.SizedBox(height: 5),
          _infoRow(
            'التاريخ',
            _formatDate(salesReturn.date),
            regularFont,
            boldFont,
          ),
          if (salesReturn.originalInvoiceId != null) ...[
            pw.SizedBox(height: 5),
            _infoRow(
              AppStrings.pdfOriginalInvoice,
              salesReturn.originalInvoiceId.toString(),
              regularFont,
              boldFont,
            ),
          ],
          if (salesReturn.reason != null &&
              salesReturn.reason!.trim().isNotEmpty) ...[
            pw.SizedBox(height: 5),
            _infoRow(
              AppStrings.pdfReturnReason,
              salesReturn.reason!,
              regularFont,
              boldFont,
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _buildSalesReturnItemsTable(
    SalesReturn salesReturn,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    final headers = [
      AppStrings.pdfProduct,
      AppStrings.pdfQuantity,
      AppStrings.pdfSellPrice,
      AppStrings.total,
    ];

    final data = salesReturn.items.map((item) {
      return [
        item.productName,
        item.quantity.toString(),
        _formatMoney(item.unitPrice),
        _formatMoney(item.subtotal),
      ];
    }).toList();

    return pw.TableHelper.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(font: boldFont, fontSize: 8),
      cellStyle: pw.TextStyle(font: regularFont, fontSize: 8),
      headerDecoration: const pw.BoxDecoration(
        color: PdfColors.grey300,
      ),
      cellAlignment: pw.Alignment.center,
      headerAlignment: pw.Alignment.center,
      border: pw.TableBorder.all(
        width: 0.5,
        color: PdfColors.black,
      ),
      cellPadding: const pw.EdgeInsets.symmetric(
        horizontal: 1.5,
        vertical: 4,
      ),
      columnWidths: {
        0: const pw.FlexColumnWidth(2.8),
        1: const pw.FlexColumnWidth(0.9),
        2: const pw.FlexColumnWidth(1.2),
        3: const pw.FlexColumnWidth(1.4),
      },
    );
  }

  pw.Widget _buildSalesReturnTotals(
    SalesReturn salesReturn,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      children: [
        _totalRow(
          AppStrings.returnsTotal,
          _formatMoney(salesReturn.total),
          regularFont,
          boldFont,
        ),
        pw.SizedBox(height: 8),
        pw.Divider(thickness: 1),
        pw.SizedBox(height: 5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              AppStrings.pdfRefundTotal,
              style: pw.TextStyle(font: boldFont, fontSize: 12),
            ),
            pw.Text(
              _formatMoney(salesReturn.total),
              style: pw.TextStyle(font: boldFont, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  /// Shared Total Row

  pw.Widget _totalRow(
    String title,
    String value,
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(font: regularFont, fontSize: 9),
        ),
        pw.Text(
          value,
          style: pw.TextStyle(font: boldFont, fontSize: 9),
        ),
      ],
    );
  }

  /// Shared Footer

  pw.Widget _buildFooter(
    pw.Font regularFont,
    pw.Font boldFont,
  ) {
    return pw.Column(
      children: [
        pw.Divider(thickness: 1),
        pw.SizedBox(height: 5),
        pw.Text(
          AppStrings.pdfThanks,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: boldFont, fontSize: 10),
        ),
        pw.SizedBox(height: 3),
        pw.Text(
          AppStrings.appName,
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(font: regularFont, fontSize: 8),
        ),
      ],
    );
  }

  /// Date Formatting

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year $hour:$minute';
  }

  /// Money Formatting

  String _formatMoney(double value) {
    return value.toStringAsFixed(2);
  }

  /// Print Sales Invoice

  Future<void> printInvoice(Invoice invoice) async {
    final bytes = await generateInvoicePdf(invoice);

    await _printPdfDirectly(
      pdfBytes: bytes,
      documentName: AppStrings.pdfDocName(
        AppStrings.pdfSalesInvoice,
        invoice.invoiceNumber,
      ),
    );
  }

  Future<void> generateAndPrintInvoice(Invoice invoice) async {
    await printInvoice(invoice);
  }

  /// Print Purchase Invoice

  Future<void> printPurchaseInvoice(
    PurchaseInvoice invoice,
  ) async {
    final bytes = await generatePurchaseInvoicePdf(invoice);

    await _printPdfDirectly(
      pdfBytes: bytes,
      documentName: AppStrings.pdfDocName(
        AppStrings.pdfPurchaseInvoice,
        invoice.invoiceNumber,
      ),
    );
  }

  Future<void> generateAndPrintPurchaseInvoice(
    PurchaseInvoice invoice,
  ) async {
    await printPurchaseInvoice(invoice);
  }

  /// Print Sales Return

  Future<void> printSalesReturn(
    SalesReturn salesReturn,
  ) async {
    final bytes = await generateSalesReturnPdf(salesReturn);

    await _printPdfDirectly(
      pdfBytes: bytes,
      documentName: AppStrings.pdfDocName(
        AppStrings.pdfSalesReturn,
        salesReturn.returnNumber,
      ),
    );
  }

  Future<void> generateAndPrintSalesReturn(
    SalesReturn salesReturn,
  ) async {
    await printSalesReturn(salesReturn);
  }
}
