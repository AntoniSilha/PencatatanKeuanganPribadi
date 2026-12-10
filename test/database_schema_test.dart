import 'package:duitin/core/database/app_database.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: ':memory:',
    );
    await database.database;
  });

  tearDown(() async {
    await database.close();
  });

  test('tabel categories dan transactions tersedia', () async {
    final db = await database.database;
    final tables = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final names = tables.map((row) => row['name']).toSet();

    expect(names, contains('categories'));
    expect(names, contains('transactions'));
  });

  test('foreign key aktif dan seed kategori berjumlah 10', () async {
    final db = await database.database;
    final pragma = await db.rawQuery('PRAGMA foreign_keys');
    expect((pragma.first.values.first as num).toInt(), 1);

    final count = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM categories',
    );
    expect((count.first['total'] as num).toInt(), 10);
  });

  test('trigger menolak jenis transaksi yang tidak cocok', () async {
    final db = await database.database;
    final income = await db.query(
      'categories',
      columns: <String>['id'],
      where: 'name = ? AND type = ?',
      whereArgs: <Object?>['Gaji', 'income'],
      limit: 1,
    );
    final categoryId = income.first['id']! as int;
    final now = DateTime.now().toIso8601String();

    await expectLater(
      db.insert('transactions', <String, Object?>{
        'category_id': categoryId,
        'type': 'expense',
        'amount': 10000,
        'description': 'Salah jenis',
        'transaction_date': '2026-05-01',
        'created_at': now,
        'updated_at': now,
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('CHECK menolak nominal nol atau negatif', () async {
    final db = await database.database;
    final expense = await db.query(
      'categories',
      columns: <String>['id'],
      where: 'type = ?',
      whereArgs: <Object?>['expense'],
      limit: 1,
    );
    final categoryId = expense.first['id']! as int;
    final now = DateTime.now().toIso8601String();

    Future<int> insert(int amount) {
      return db.insert('transactions', <String, Object?>{
        'category_id': categoryId,
        'type': 'expense',
        'amount': amount,
        'description': null,
        'transaction_date': '2026-05-01',
        'created_at': now,
        'updated_at': now,
      });
    }

    await expectLater(insert(0), throwsA(isA<DatabaseException>()));
    await expectLater(insert(-5000), throwsA(isA<DatabaseException>()));
  });

  test('foreign key menolak hapus kategori yang masih dipakai', () async {
    final db = await database.database;
    final category = await db.query(
      'categories',
      columns: <String>['id'],
      where: 'type = ?',
      whereArgs: <Object?>['income'],
      limit: 1,
    );
    final categoryId = category.first['id']! as int;
    final now = DateTime.now().toIso8601String();

    await db.insert('transactions', <String, Object?>{
      'category_id': categoryId,
      'type': 'income',
      'amount': 50000,
      'description': 'Terpakai',
      'transaction_date': '2026-05-02',
      'created_at': now,
      'updated_at': now,
    });

    await expectLater(
      db.delete(
        'categories',
        where: 'id = ?',
        whereArgs: <Object?>[categoryId],
      ),
      throwsA(isA<DatabaseException>()),
    );
  });
}