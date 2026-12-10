import 'package:uas_flutter/core/database/app_database.dart';
import 'package:uas_flutter/core/errors/app_exception.dart';
import 'package:uas_flutter/core/models/transaction_type.dart';
import 'package:uas_flutter/features/categories/repositories/category_repository.dart';
import 'package:uas_flutter/features/categories/viewmodels/category_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late CategoryRepository repository;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: ':memory:',
    );
    await database.database;
    repository = CategoryRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('create melakukan trim dan getById mengembalikan data', () async {
    final category = await repository.create(
      name: '  Makanan Test  ',
      type: TransactionType.expense,
    );

    expect(category.name, 'Makanan Test');
    expect(category.type, TransactionType.expense);

    final loaded = await repository.getById(category.id);
    expect(loaded, isNotNull);
    expect(loaded!.name, 'Makanan Test');
  });

  test('duplikat nama pada jenis yang sama ditolak case-insensitive', () async {
    await repository.create(
      name: 'Belanja Test',
      type: TransactionType.expense,
    );

    await expectLater(
      repository.create(name: 'belanja test', type: TransactionType.expense),
      throwsA(
        isA<AppException>().having(
          (error) => error.message,
          'message',
          contains('sudah ada'),
        ),
      ),
    );
  });

  test('nama sama pada jenis berbeda diterima', () async {
    final income = await repository.create(
      name: 'Lainnya Test',
      type: TransactionType.income,
    );
    final expense = await repository.create(
      name: 'Lainnya Test',
      type: TransactionType.expense,
    );

    expect(income.type, TransactionType.income);
    expect(expense.type, TransactionType.expense);
  });

  test('getByType hanya mengembalikan jenis yang diminta', () async {
    final rows = await repository.getByType(TransactionType.income);
    expect(rows, isNotEmpty);
    expect(
      rows.every((category) => category.type == TransactionType.income),
      isTrue,
    );
  });

  test('update nama berhasil dan perubahan jenis terpakai ditolak', () async {
    final category = await repository.create(
      name: 'Kategori Ubah',
      type: TransactionType.expense,
    );

    final updated = await repository.update(
      id: category.id,
      name: 'Kategori Baru',
    );
    expect(updated.name, 'Kategori Baru');

    final db = await database.database;
    final now = DateTime.now().toIso8601String();
    await db.insert('transactions', <String, Object?>{
      'category_id': category.id,
      'type': 'expense',
      'amount': 25000,
      'description': 'Transaksi uji',
      'transaction_date': '2026-05-01',
      'created_at': now,
      'updated_at': now,
    });

    await expectLater(
      repository.update(
        id: category.id,
        name: 'Kategori Baru',
        type: TransactionType.income,
      ),
      throwsA(
        isA<AppException>().having(
          (error) => error.message,
          'message',
          contains('Jenis kategori tidak dapat diubah'),
        ),
      ),
    );
  });

  test('hapus kategori terpakai ditolak, kategori bebas berhasil', () async {
    final used = await repository.create(
      name: 'Terpakai Test',
      type: TransactionType.expense,
    );
    final db = await database.database;
    final now = DateTime.now().toIso8601String();
    await db.insert('transactions', <String, Object?>{
      'category_id': used.id,
      'type': 'expense',
      'amount': 10000,
      'description': null,
      'transaction_date': '2026-05-02',
      'created_at': now,
      'updated_at': now,
    });

    await expectLater(
      repository.delete(used.id),
      throwsA(
        isA<AppException>().having(
          (error) => error.message,
          'message',
          contains('masih digunakan oleh transaksi'),
        ),
      ),
    );
    expect(await repository.getById(used.id), isNotNull);

    final free = await repository.create(
      name: 'Bebas Test',
      type: TransactionType.expense,
    );
    await repository.delete(free.id);
    expect(await repository.getById(free.id), isNull);
  });
}
