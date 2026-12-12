import 'package:flutter/material.dart';

import 'app_colors.dart';

/// كل أنماط الخطوط في مكان واحد.
/// الخط الأساسي (Cairo) بييجي من الـ Theme، فمش محتاجين نكتبه هنا.
class AppTextStyles {
  AppTextStyles._();

  // ============================================================
  // Titles
  // ============================================================

  /// عنوان الصفحة الكبير (مثال: إعدادات، إحصائيات المحل)
  static const TextStyle pageTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 25,
    fontWeight: FontWeight.w800,
  );

  /// عنوان الهيدر داخل الصفحة (مثال: إدارة المنتجات)
  static const TextStyle headerTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 20,
    fontWeight: FontWeight.w700,
  );

  /// عنوان قسم (مثال: ملخص المبيعات)
  static const TextStyle sectionTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  /// عنوان كارت / عنصر في قائمة
  static const TextStyle cardTitle = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );

  // ============================================================
  // Body
  // ============================================================

  static const TextStyle body = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
  );

  static const TextStyle bodyBold = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w700,
  );

  /// نص ثانوي (وصف تحت عنوان)
  static const TextStyle subtitle = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 14,
  );

  static const TextStyle caption = TextStyle(
    color: AppColors.textSecondary,
    fontSize: 12,
  );

  static const TextStyle captionHint = TextStyle(
    color: AppColors.textHint,
    fontSize: 11,
  );

  // ============================================================
  // Numbers & Money
  // ============================================================

  /// سعر في قائمة
  static const TextStyle price = TextStyle(
    color: AppColors.primaryDark,
    fontSize: 15,
    fontWeight: FontWeight.w700,
  );

  /// إجمالي كبير (مثال: إجمالي الفاتورة في الـ POS)
  static const TextStyle amountLarge = TextStyle(
    color: AppColors.primaryDark,
    fontSize: 31,
    fontWeight: FontWeight.w800,
  );

  /// رقم في كارت إحصائي
  static const TextStyle statValue = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 21,
    fontWeight: FontWeight.w800,
  );

  // ============================================================
  // Buttons & Labels
  // ============================================================

  static const TextStyle buttonLarge = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w700,
  );

  static const TextStyle label = TextStyle(
    color: AppColors.textPrimary,
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );

  /// عناوين أعمدة الجداول
  static const TextStyle tableHeader = TextStyle(
    color: AppColors.primaryDark,
    fontSize: 12,
    fontWeight: FontWeight.w700,
  );

  // ============================================================
  // Status
  // ============================================================

  static const TextStyle errorText = TextStyle(
    color: AppColors.dangerDark,
    fontWeight: FontWeight.w500,
  );

  // ============================================================
  // Old names (مؤقتًا)
  // ============================================================

  @Deprecated('Use AppTextStyles.price')
  static const TextStyle priceEmphasis = price;
}