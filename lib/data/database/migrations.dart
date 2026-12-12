import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// كل migration دالة بتنفذ على الداتا بيز عشان تنقلها
/// من الإصدار (key - 1) للإصدار (key).
typedef Migration = Future<void> Function(Database db);

/// ⚠️ قواعد ثابتة:
/// 1) ممنوع تعدل migration اتبعت لعملاء قبل كده.
/// 2) أي تغيير جديد = رقم جديد.
/// 3) الإضافة بس: عمود بقيمة DEFAULT أو جدول IF NOT EXISTS.
/// 4) أي تغيير هنا لازم يتكرر في _onCreate عشان العميل الجديد
///    يطلع بنفس شكل العميل القديم بعد الترقية.
final Map<int, Migration> migrations = {
  2: (db) async {
    await addColumnIfMissing(
      db,
      'sales_invoice_items',
      'unit_cost',
      'REAL NOT NULL DEFAULT 0',
    );
    await addColumnIfMissing(
      db,
      'sales_return_items',
      'unit_cost',
      'REAL NOT NULL DEFAULT 0',
    );
  },

  // 3: (db) async {
  //   // التحديث الجاي هنا
  // },
};

/// آخر إصدار معروف (بيتحسب تلقائي من الـ map).
int get latestDatabaseVersion =>
    migrations.keys.fold(1, (max, v) => v > max ? v : max);

/// بينفذ كل migration من (from+1) لحد (to) بالترتيب.
Future<void> runMigrations(Database db, int from, int to) async {
  for (var v = from + 1; v <= to; v++) {
    final migration = migrations[v];
    if (migration == null) {
      throw StateError('Migration for version $v is missing');
    }
    await migration(db);
  }
}

// ------------------------------------------------------------
// Helpers
// ------------------------------------------------------------

Future<bool> columnExists(
    DatabaseExecutor db,
    String table,
    String column,
    ) async {
  final columns = await db.rawQuery('PRAGMA table_info($table)');
  return columns.any((row) => row['name'] == column);
}

Future<void> addColumnIfMissing(
    DatabaseExecutor db,
    String table,
    String column,
    String definition,
    ) async {
  if (!await columnExists(db, table, column)) {
    await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
  }
}