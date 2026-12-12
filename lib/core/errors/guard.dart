import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../constants/app_strings.dart';
import 'error_logger.dart';
import 'failure.dart';
import 'result.dart';

/// بتختصر الـ try/catch المكرر في كل Repository.
///
/// [message]          الرسالة اللي تظهر للمستخدم لو حصل خطأ غير متوقع.
/// [duplicateMessage] الرسالة لو القيمة مكررة (UNIQUE constraint).
Future<Result<T>> guard<T>(
    Future<T> Function() action, {
      required String message,
      String? duplicateMessage,
    }) async {
  try {
    return Result.success(await action());
  } on Failure catch (failure) {
    // أخطاء متوقعة (مخزون، منتج مش موجود...) بنعرضها زي ما هي.
    return Result.failure(failure);
  } on DatabaseException catch (e, st) {
    if (e.isUniqueConstraintError()) {
      return Result.failure(
        DuplicateFailure(duplicateMessage ?? AppStrings.errDuplicate),
      );
    }
    ErrorLogger.log(e, stack: st, context: message);
    return Result.failure(DatabaseFailure(message));
  } catch (e, st) {
    ErrorLogger.log(e, stack: st, context: message);
    return Result.failure(UnexpectedFailure(message));
  }
}