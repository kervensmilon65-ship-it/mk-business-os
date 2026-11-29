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
  static const _editableTables = {'products', 'customers', 'expenses'};
  static const _sumColumns = {'sales': {'total'}, 'expenses': {'amount'}};

  Future<List<Map<String, dynamic>>> all(String table) async {
    if (!_tables.contains(table)) throw ArgumentError('Tabla no permitida: $table');
    return (await database).query(table, orderBy: 'id DESC');
  }

  void _validateValues(String table, Map<String, Object?> values) {
    if (table == 'products') {
      final name = values['name'];
      final price = values['price'];
      final cost = values['cost'];
      final stock = values['stock'];
      final minStock = values['min_stock'] ?? 0;
      if (name is! String || name.trim().isEmpty) throw ArgumentError('El nombre del producto es obligatorio.');
      if (price is! num || !price.isFinite || price < 0) throw ArgumentError('El precio debe ser un número válido y no negativo.');
      if (cost is! num || !cost.isFinite || cost < 0) throw ArgumentError('El costo debe ser un número válido y no negativo.');
      if (stock is! int || stock < 0 || minStock is! int || minStock < 0) throw ArgumentError('Las existencias y el stock mínimo deben ser enteros no negativos.');
    } else if (table == 'customers') {
      if (values['name'] is! String || (values['name'] as String).trim().isEmpty) {
        throw ArgumentError('El nombre del cliente es obligatorio.');
      }
    } else if (table == 'expenses') {
      final title = values['title'];
      final amount = values['amount'];
      if (title is! String || title.trim().isEmpty) throw ArgumentError('El concepto del gasto es obligatorio.');
      if (amount is! num || !amount.isFinite || amount <= 0) throw ArgumentError('El monto del gasto debe ser mayor que cero.');
    }
  }

  Future<int> add(String table, Map<String, Object?> values) async {
    if (!_editableTables.contains(table)) throw ArgumentError('No se permite crear registros directamente en $table.');
    _validateValues(table, values);
    return (await database).insert(table, values);
  }

  Future<int> edit(String table, int id, Map<String, Object?> values) async {
    if (!_editableTables.contains(table)) throw ArgumentError('No se permite editar registros de $table.');
    _validateValues(table, values);
    return (await database).update(table, values, where: 'id=?', whereArgs: [id]);
  }

  Future<int> remove(String table, int id) async {
    if (!_editableTables.contains(table)) throw ArgumentError('No se permite eliminar registros de $table.');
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
        if (id is! int || qty is! int || qty <= 0 || !seen.add(id)) {
          throw ArgumentError('Hay un producto con datos de venta inválidos o repetidos.');
        }
        // Price and name are read from SQLite, never trusted from the UI/cart.
        final rows = await txn.query(
          'products',
          columns: ['name', 'price', 'stock'],
          where: 'id=?',
          whereArgs: [id],
          limit: 1,
        );
        if (rows.isEmpty) throw StateError('Uno de los productos ya no existe.');
        final product = rows.first;
        final stock = (product['stock'] as num).toInt();
        final price = (product['price'] as num).toDouble();
        if (stock < qty) throw StateError('Existencias insuficientes para ${product['name']}.');
        if (!price.isFinite || price < 0) throw StateError('El precio guardado del producto no es válido.');
        total += price * qty;
        normalized.add({
          'id': id,
          'name': product['name'].toString(),
          'qty': qty,
          'price': price,
        });
      }

      if (!total.isFinite || total <= 0) throw ArgumentError('El total de la venta no es válido.');
      final saleId = await txn.insert('sales', {
        'total': total,
        'created_at': DateTime.now().toIso8601String(),
      });
      for (final item in normalized) {
        final changed = await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ? AND stock >= ?',
          [item['qty'], item['id'], item['qty']],
        );
        if (changed != 1) throw StateError('No se pudo actualizar el inventario. La venta fue cancelada.');
        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item['id'],
          'name': item['name'],
          'qty': item['qty'],
          'price': item['price'],
        });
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
