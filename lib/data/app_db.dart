import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDb {
  AppDb._();
  static final AppDb instance = AppDb._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final root = await getDatabasesPath();
    _db = await openDatabase(
      join(root, 'mk_business_os.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('CREATE TABLE products(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, code TEXT, description TEXT, category TEXT, price REAL NOT NULL, cost REAL NOT NULL, stock INTEGER NOT NULL, min_stock INTEGER NOT NULL DEFAULT 0)');
        await db.execute('CREATE TABLE customers(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT, email TEXT)');
        await db.execute('CREATE TABLE sales(id INTEGER PRIMARY KEY AUTOINCREMENT, total REAL NOT NULL, created_at TEXT NOT NULL)');
        await db.execute('CREATE TABLE sale_items(id INTEGER PRIMARY KEY AUTOINCREMENT, sale_id INTEGER NOT NULL, product_id INTEGER NOT NULL, name TEXT NOT NULL, qty INTEGER NOT NULL, price REAL NOT NULL)');
        await db.execute('CREATE TABLE expenses(id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, amount REAL NOT NULL, created_at TEXT NOT NULL)');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          final columns = await db.rawQuery('PRAGMA table_info(products)');
          final names = columns.map((column) => column['name']).toSet();
          if (!names.contains('description')) await db.execute('ALTER TABLE products ADD COLUMN description TEXT');
          if (!names.contains('category')) await db.execute('ALTER TABLE products ADD COLUMN category TEXT');
        }
      },
    );
    return _db!;
  }

  static const _tables = {'products', 'customers', 'sales', 'sale_items', 'expenses'};
  static const _sumColumns = {'sales': {'total'}, 'expenses': {'amount'}};

  Future<List<Map<String, dynamic>>> all(String table) async {
    if (!_tables.contains(table)) throw ArgumentError('Tabla no permitida: $table');
    return (await database).query(table, orderBy: 'id DESC');
  }

  Future<int> add(String table, Map<String, Object?> values) async {
    if (!_tables.contains(table)) throw ArgumentError('Tabla no permitida: $table');
    return (await database).insert(table, values);
  }

  Future<int> edit(String table, int id, Map<String, Object?> values) async {
    if (!_tables.contains(table)) throw ArgumentError('Tabla no permitida: $table');
    return (await database).update(table, values, where: 'id=?', whereArgs: [id]);
  }

  Future<int> remove(String table, int id) async {
    if (!_tables.contains(table)) throw ArgumentError('Tabla no permitida: $table');
    return (await database).delete(table, where: 'id=?', whereArgs: [id]);
  }

  Future<void> registerSale(List<Map<String, dynamic>> cart) async {
    if (cart.isEmpty) throw ArgumentError('La venta no puede estar vacía.');
    final db = await database;
    await db.transaction((txn) async {
      double total = 0;
      final normalized = <Map<String, Object?>>[];
      final seen = <int>{};

      for (final item in cart) {
        final id = item['id'];
        final qty = item['qty'];
        final priceValue = item['price'];
        if (id is! int || qty is! int || qty <= 0 || priceValue is! num) {
          throw ArgumentError('Hay un producto con datos de venta inválidos.');
        }
        final price = priceValue.toDouble();
        if (!price.isFinite || price < 0 || !seen.add(id)) {
          throw ArgumentError('Revisa los precios y productos repetidos de la venta.');
        }
        final stockRows = await txn.query('products', columns: ['name', 'stock'], where: 'id=?', whereArgs: [id], limit: 1);
        if (stockRows.isEmpty || (stockRows.first['stock'] as num).toInt() < qty) {
          throw Exception('Existencias insuficientes para ${item['name']}');
        }
        total += price * qty;
        normalized.add({'id': id, 'name': (item['name'] ?? stockRows.first['name']).toString(), 'qty': qty, 'price': price});
      }

      if (!total.isFinite) throw ArgumentError('El total de la venta no es válido.');
      final saleId = await txn.insert('sales', {'total': total, 'created_at': DateTime.now().toIso8601String()});
      for (final item in normalized) {
        final changed = await txn.rawUpdate('UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?', [item['qty'], item['id'], item['qty']]);
        if (changed != 1) throw Exception('No se pudo actualizar el inventario. La venta fue cancelada.');
        await txn.insert('sale_items', {'sale_id': saleId, 'product_id': item['id'], 'name': item['name'], 'qty': item['qty'], 'price': item['price']});
      }
    });
  }

  Future<double> sum(String table, String column) async {
    if (!_sumColumns.containsKey(table) || !_sumColumns[table]!.contains(column)) {
      throw ArgumentError('Cálculo no permitido para $table.$column');
    }
    final rows = await (await database).rawQuery('SELECT COALESCE(SUM($column),0) AS total FROM $table');
    return (rows.first['total'] as num).toDouble();
  }
}
