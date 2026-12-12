import 'package:MatrixPOS/data/database/migrations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('migration v1 -> v2 يضيف unit_cost ويحافظ على الداتا', () async {
    final db = await databaseFactory.openDatabase(inMemoryDatabasePath);

    // شكل الإصدار 1 (قبل unit_cost)
    await db.execute('''
      CREATE TABLE sales_invoice_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        subtotal REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sales_return_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        return_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        product_name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unit_price REAL NOT NULL,
        subtotal REAL NOT NULL
      )
    ''');

    await db.insert('sales_invoice_items', {
      'invoice_id': 1,
      'product_id': 1,
      'product_name': 'ديتول',
      'quantity': 3,
      'unit_price': 20.0,
      'subtotal': 60.0,
    });

    await runMigrations(db, 1, 2);

    final rows = await db.query('sales_invoice_items');
    expect(rows.length, 1); // الداتا لسه موجودة
    expect(rows.first['product_name'], 'ديتول'); // من غير تغيير
    expect(rows.first['unit_cost'], 0); // العمود الجديد بقيمته الافتراضية

    // تشغيله مرتين ما يكسرش حاجة
    await runMigrations(db, 1, 2);

    await db.close();
  });
}
