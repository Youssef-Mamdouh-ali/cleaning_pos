import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// يكتب الأخطاء في ملف جنب الداتا بيز: C:\MatrixPOS\Data\Logs\errors.log
/// عشان تقدر تطلب الملف ده من المحل لو حصلت مشكلة.
/// ممنوع يرمي أي استثناء (الـ logger مش لازم يكسر التطبيق).
class ErrorLogger {
  ErrorLogger._();

  static const String _directory = r'C:\MatrixPOS\Data\Logs';
  static const String _fileName = 'errors.log';
  static const int _maxBytes = 1024 * 1024; // 1MB

  static void log(
      Object error, {
        StackTrace? stack,
        String? context,
      }) {
    debugPrint('[ERROR] ${context ?? ''} $error');
    if (stack != null) debugPrint(stack.toString());

    unawaited(_write(error, stack, context));
  }

  static Future<void> _write(
      Object error,
      StackTrace? stack,
      String? context,
      ) async {
    try {
      final dir = Directory(_directory);
      if (!await dir.exists()) await dir.create(recursive: true);

      final file = File('${dir.path}\\$_fileName');

      // لو الملف كبر نحوله لنسخة قديمة (نحتفظ بواحدة بس).
      if (await file.exists() && await file.length() > _maxBytes) {
        final old = File('${dir.path}\\$_fileName.old');
        if (await old.exists()) await old.delete();
        await file.rename(old.path);
      }

      final entry = StringBuffer()
        ..writeln('--- ${DateTime.now().toIso8601String()} ---')
        ..writeln('context: ${context ?? '-'}')
        ..writeln('error: $error');
      if (stack != null) entry.writeln(stack);
      entry.writeln();

      await File('${dir.path}\\$_fileName').writeAsString(
        entry.toString(),
        mode: FileMode.append,
        flush: true,
      );
    } catch (_) {
      // نتجاهل أي فشل في الكتابة.
    }
  }
}