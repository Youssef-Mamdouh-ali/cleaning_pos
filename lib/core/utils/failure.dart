sealed class Failure implements Exception {
  final String message;
  const Failure(this.message);

  @override
  String toString() => message;
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'حدث خطأ أثناء التعامل مع قاعدة البيانات']);
}

final class DuplicateFailure extends Failure {
  const DuplicateFailure([super.message = 'هذه القيمة مسجلة من قبل']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'العنصر المطلوب غير موجود']);
}

final class InsufficientStockFailure extends Failure {
  final String productName;
  InsufficientStockFailure(this.productName)
      : super('الكمية المطلوبة من "$productName" أكبر من المتاح بالمخزون');
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'حدث خطأ غير متوقع']);
}