import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final root = await getDatabasesPath();
    _db = await openDatabase(join(root, 'mk_business_os.db'),
      version: 2, onCreate: (db, version) async {
        await db.execute('CREATE TABLE products(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, code TEXT, description TEXT, category TEXT, price REAL NOT NULL, cost REAL NOT NULL, stock INTEGER NOT NULL, min_stock INTEGER NOT NULL DEFAULT 0)');
        await db.execute('CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT, email TEXT)');
        await db.execute('CREATE TABLE sales(id INTEGER PRIMARY KEY AUTOINCREMENT, total REAL NOT NULL, created_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE sale_items(id INTEGER PRIMARY KEY AUTOINCREMENT, sale_id INTEGER NOT NULL, product_id INTEGER NOT NULL, name TEXT NOT NULL, qty INTEGER NOT NULL, price REAL NOT NULL)');
        await db.execute('CREATE TABLE expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, amount REAL NOT NULL, created_at TEXT NOT NULL)');
      }, onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE products ADD COLUMN description TEXT');
          await db.execute('ALTER TABLE products ADD COLUMN category TEXT');
        }
      });
    return _db!;
  }

  Future<List<Map<String,dynamic>>> all(String table) async => (await database).query(table, orderBy: 'id DESC');
  Future<int> add(String table, Map<String,Object?> values) async => (await database).insert(table, values);
  Future<int> edit(String table, int id, Map<String,Object?> values) async => (await database).update(table, values, where: 'id=?', whereArgs: [id]);
  Future<int> remove(String table, int id) async => (await database).delete(table, where: 'id=?', whereArgs: [id]);

  Future<void> registerSale(List<Map<String,dynamic>> cart) async {
    final db = await database;
    await db.transaction((txn) async {
      double total = 0;
      for (final item in cart) {
        total += (item['price'] as num) * (item['qty'] as int);
        final stock = await txn.query('products', columns: ['stock'], where: 'id=?', whereArgs: [item['id']]);
        if (stock.isEmpty || (stock.first['stock'] as int) < (item['qty'] as int)) {
          throw Exception('Existencias insuficientes para ${item['name']}');
        }
      }
      final saleId = await txn.insert('sales', {'total': total, 'created_at': DateTime.now().toIso8601String()});
      for (final item in cart) {
        await txn.insert('sale_items', {'sale_id': saleId, 'product_id': item['id'], 'name': item['name'], 'qty': item['qty'], 'price': item['price']});
        await txn.rawUpdate('UPDATE products SET stock = stock - ? WHERE id = ?', [item['qty'], item['id']]);
      }
    });
  }

  Future<double> sum(String table, String column) async {
    final rows = await (await database).rawQuery('SELECT COALESCE(SUM($column),0) AS total FROM $table');
    return (rows.first['total'] as num).toDouble();
  }
}
