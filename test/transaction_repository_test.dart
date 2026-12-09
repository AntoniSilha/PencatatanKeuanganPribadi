import 'package:duitin/core/database/app_database.dart';
import 'package:duitin/core/errors/app_exception.dart';
import 'package:duitin/core/models/transaction_type.dart';
import 'package:duitin/features/categories/models/category.dart';
import 'package:duitin/features/categories/repositories/category_repository.dart';
import 'package:duitin/features/transactions/repositories/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late CategoryRepository categoryRepository;
  late TransactionRepository repository;
  late Category incomeCategory;
  late Category expenseCategory;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: ':memory:',
    );
    await database.database;
    categoryRepository = CategoryRepository(database);
    repository = TransactionRepository(database, categoryRepository);
    incomeCategory = await categoryRepository.create(
      name: 'Gaji Repo Test',
      type: TransactionType.income,
    );
    expenseCategory = await categoryRepository.create(
      name: 'Makan Repo Test',
      type: TransactionType.expense,
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('getByMonth hanya mengambil transaksi dalam bulan', () async {
    await repository.create(
      categoryId: incomeCategory.id,
      type: TransactionType.income,
      amount: 100000,
      transactionDate: DateTime(2026, 5, 31),
    );
    await repository.create(
      categoryId: incomeCategory.id,
      type: TransactionType.income,
      amount: 200000,
      transactionDate: DateTime(2026, 6, 1),
    );

    final may = await repository.getByMonth(2026, 5);
    final june = await repository.getByMonth(2026, 6);

    expect(may, hasLength(1));
    expect(may.single.amount, 100000);
    expect(june, hasLength(1));
    expect(june.single.amount, 200000);
  });

  test('ringkasan menghitung pemasukan, pengeluaran, dan saldo', () async {
    await repository.create(
      categoryId: incomeCategory.id,
      type: TransactionType.income,
      amount: 500000,
      transactionDate: DateTime(2026, 5, 1),
    );
    await repository.create(
      categoryId: expenseCategory.id,
      type: TransactionType.expense,
      amount: 125000,
      transactionDate: DateTime(2026, 5, 2),
    );

    final summary = await repository.getMonthlySummary(2026, 5);

    expect(summary.totalIncome, 500000);
    expect(summary.totalExpense, 125000);
    expect(summary.balance, 375000);
  });

  test('bulan kosong menghasilkan ringkasan nol', () async {
    final summary = await repository.getMonthlySummary(2026, 12);

    expect(summary.totalIncome, 0);
    expect(summary.totalExpense, 0);
    expect(summary.balance, 0);
  });

  test('create menolak nominal nol atau negatif', () async {
    await expectLater(
      repository.create(
        categoryId: expenseCategory.id,
        type: TransactionType.expense,
        amount: 0,
        transactionDate: DateTime(2026, 5, 1),
      ),
      throwsA(
        isA<AppException>().having(
          (error) => error.message,
          'message',
          contains('lebih besar dari nol'),
        ),
      ),
    );
  });

  test('create menolak jenis kategori yang berbeda', () async {
    await expectLater(
      repository.create(
        categoryId: incomeCategory.id,
        type: TransactionType.expense,
        amount: 10000,
        transactionDate: DateTime(2026, 5, 1),
      ),
      throwsA(
        isA<AppException>().having(
          (error) => error.message,
          'message',
          contains('tidak sesuai dengan jenis transaksi'),
        ),
      ),
    );
  });

  test('update dapat memindahkan transaksi ke bulan lain', () async {
    final created = await repository.create(
      categoryId: incomeCategory.id,
      type: TransactionType.income,
      amount: 175000,
      transactionDate: DateTime(2026, 5, 12),
    );

    await repository.update(
      id: created.id,
      categoryId: incomeCategory.id,
      type: TransactionType.income,
      amount: 175000,
      transactionDate: DateTime(2026, 6, 12),
    );

    expect(await repository.getByMonth(2026, 5), isEmpty);
    final june = await repository.getByMonth(2026, 6);
    expect(june, hasLength(1));
    expect(june.single.id, created.id);
  });
}
