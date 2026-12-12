import 'package:intl/intl.dart';

import '../constants/app_strings.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'ar_EG',
    symbol: AppStrings.currency,
    decimalDigits: 2,
  );

  static final NumberFormat _number = NumberFormat('#,##0.00', 'en_US');

  /// مبلغ بتنسيق عربي مع رمز العملة (القوائم والكروت).
  static String currency(num value) => _currency.format(value);

  /// رقم بأرقام إنجليزية وفواصل آلاف (الإحصائيات).
  static String number(num value) => _number.format(value);

  /// نفس الرقم السابق ومعاه اسم العملة.
  static String money(num value) => '${number(value)} ${AppStrings.currency}';

  static String date(DateTime d) => DateFormat('dd/MM/yyyy').format(d);
}