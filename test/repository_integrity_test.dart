import 'dart:io';

import 'package:duitin/core/database/app_database.dart';
import 'package:duitin/core/errors/app_exception.dart';
import 'package:duitin/core/models/transaction_type.dart';
import 'package:duitin/features/categories/repositories/category_repository.dart';
import 'package:duitin/features/transactions/repositories/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late CategoryRepository categoryRepository;
  late TransactionRepository transactionRepository;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: ':memory:',
    );
    await database.database;
    categoryRepository = CategoryRepository(database);
    transactionRepository = TransactionRepository(database, categoryRepository);
  });

  tearDown(() async {
    await database.close();
  });

  test('kategori yang masih digunakan transaksi tidak dapat dihapus', () async {
    final category = await categoryRepository.create(
      name: 'Kategori Terpakai',
      type: TransactionType.expense,
    );
    await transactionRepository.create(
      categoryId: category.id,
      type: TransactionType.expense,
      amount: 50000,
      transactionDate: DateTime(2026, 4, 4),
    );

    await expectLater(
      categoryRepository.delete(category.id),
      throwsA(
        isA<AppException>().having(
              (error) => error.message,
          'message',
          contains('masih digunakan oleh transaksi'),
        ),
      ),
    );

    expect(await categoryRepository.getById(category.id), isNotNull);
    final transactions = await transactionRepository.getByMonth(2026, 4);
    expect(transactions, hasLength(1));
  });

  test('jenis kategori yang sudah dipakai tidak dapat diubah', () async {
    final category = await categoryRepository.create(
      name: 'Kategori Tetap',
      type: TransactionType.income,
    );
    await transactionRepository.create(
      categoryId: category.id,
      type: TransactionType.income,
      amount: 100000,
      transactionDate: DateTime(2026, 4, 5),
    );

    await expectLater(
      categoryRepository.update(
        id: category.id,
        name: category.name,
        type: TransactionType.expense,
      ),
      throwsA(
        isA<AppException>().having(
              (error) => error.message,
          'message',
          contains('Jenis kategori tidak dapat diubah'),
        ),
      ),
    );

    final reloaded = await categoryRepository.getById(category.id);
    expect(reloaded?.type, TransactionType.income);
  });

  test(
    'data tetap tersedia setelah database ditutup dan dibuka kembali',
        () async {
      final directory = await Directory.systemTemp.createTemp(
        'duitin_persistence_',
      );
      final databasePath = path.join(directory.path, 'duitin_test.db');
      AppDatabase? persistentDatabase;

      try {
        persistentDatabase = AppDatabase(
          factory: databaseFactoryFfi,
          databasePath: databasePath,
        );
        final categories = CategoryRepository(persistentDatabase);
        final transactions = TransactionRepository(
          persistentDatabase,
          categories,
        );

        final category = await categories.create(
          name: 'Kategori Persistensi',
          type: TransactionType.income,
        );
        await transactions.create(
          categoryId: category.id,
          type: TransactionType.income,
          amount: 99000,
          description: 'Data tetap ada',
          transactionDate: DateTime(2026, 7, 1),
        );

        await persistentDatabase.close();
        persistentDatabase = null;

        final reopenedDatabase = AppDatabase(
          factory: databaseFactoryFfi,
          databasePath: databasePath,
        );
        final reopenedCategories = CategoryRepository(reopenedDatabase);
        final reopenedTransactions = TransactionRepository(
          reopenedDatabase,
          reopenedCategories,
        );

        final rows = await reopenedTransactions.getByMonth(2026, 7);
        expect(rows, hasLength(1));
        expect(rows.single.amount, 99000);
        expect(rows.single.description, 'Data tetap ada');
        expect(rows.single.categoryName, 'Kategori Persistensi');

        await reopenedDatabase.close();
      } finally {
        await persistentDatabase?.close();
        await directory.delete(recursive: true);
      }
    },
  );
}