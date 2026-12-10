import 'package:duitin/core/database/app_database.dart';
import 'package:duitin/core/errors/app_exception.dart';
import 'package:duitin/core/models/transaction_type.dart';
import 'package:duitin/features/categories/models/category.dart';
import 'package:duitin/features/categories/repositories/category_repository.dart';
import 'package:duitin/features/transactions/repositories/transaction_repository.dart';
import 'package:duitin/features/transactions/viewmodels/transaction_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late CategoryRepository categoryRepository;
  late TransactionRepository transactionRepository;
  late Category incomeCategory;
  late Category expenseCategory;
  late TransactionViewModel viewModel;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: ':memory:',
    );
    await database.database;
    categoryRepository = CategoryRepository(database);
    transactionRepository = TransactionRepository(database, categoryRepository);
    incomeCategory = await categoryRepository.create(
      name: 'Gaji Pengujian',
      type: TransactionType.income,
    );
    expenseCategory = await categoryRepository.create(
      name: 'Makan Pengujian',
      type: TransactionType.expense,
    );
    viewModel = TransactionViewModel(
      transactionRepository,
      initialMonth: DateTime(2026, 5),
    );
    await viewModel.loadMonth(DateTime(2026, 5));
  });

  tearDown(() async {
    viewModel.dispose();
    await database.close();
  });

  test(
    'tambah pemasukan lewat ViewModel memperbarui daftar dan ringkasan',
    () async {
      final success = await viewModel.saveTransaction(
        type: TransactionType.income,
        categoryId: incomeCategory.id,
        amount: 250000,
        transactionDate: DateTime(2026, 5, 10),
        description: 'Gaji bulan Mei',
      );

      expect(success, isTrue);
      expect(viewModel.monthTransactions, hasLength(1));
      expect(viewModel.monthTransactions.single.amount, 250000);
      expect(viewModel.visibleTransactions, hasLength(1));

      final persisted = await transactionRepository.getByMonth(2026, 5);
      expect(persisted, hasLength(1));
      expect(persisted.single.description, 'Gaji bulan Mei');
      expect(persisted.single.categoryName, 'Gaji Pengujian');

      expect(viewModel.summary.totalIncome, 250000);
      expect(viewModel.summary.totalExpense, 0);
      expect(viewModel.summary.balance, 250000);
    },
  );

  test('tambah pengeluaran mengubah total pengeluaran dan saldo', () async {
    await viewModel.saveTransaction(
      type: TransactionType.income,
      categoryId: incomeCategory.id,
      amount: 500000,
      transactionDate: DateTime(2026, 5, 1),
    );
    final success = await viewModel.saveTransaction(
      type: TransactionType.expense,
      categoryId: expenseCategory.id,
      amount: 125000,
      transactionDate: DateTime(2026, 5, 2),
      description: 'Makan siang',
    );

    expect(success, isTrue);
    expect(viewModel.monthTransactions, hasLength(2));
    expect(viewModel.summary.totalIncome, 500000);
    expect(viewModel.summary.totalExpense, 125000);
    expect(viewModel.summary.balance, 375000);
  });

  test('pencarian dan filter hanya mengubah daftar, bukan ringkasan', () async {
    await viewModel.saveTransaction(
      type: TransactionType.income,
      categoryId: incomeCategory.id,
      amount: 300000,
      transactionDate: DateTime(2026, 5, 3),
      description: 'Gaji tambahan',
    );
    await viewModel.saveTransaction(
      type: TransactionType.expense,
      categoryId: expenseCategory.id,
      amount: 40000,
      transactionDate: DateTime(2026, 5, 4),
      description: 'Makan malam',
    );

    final summaryBefore = viewModel.summary;
    viewModel.setSearchQuery('makan');
    expect(viewModel.visibleTransactions, hasLength(1));
    expect(viewModel.visibleTransactions.single.description, 'Makan malam');
    expect(viewModel.monthTransactions, hasLength(2));
    expect(viewModel.summary.totalIncome, summaryBefore.totalIncome);
    expect(viewModel.summary.totalExpense, summaryBefore.totalExpense);

    viewModel.setTypeFilter(TransactionType.income);
    expect(viewModel.visibleTransactions, isEmpty);
    expect(viewModel.summary.totalIncome, 300000);
    expect(viewModel.summary.totalExpense, 40000);
  });

  test(
    'ubah tanggal transaksi memperbarui bulan asal dan bulan tujuan',
    () async {
      await viewModel.saveTransaction(
        type: TransactionType.income,
        categoryId: incomeCategory.id,
        amount: 175000,
        transactionDate: DateTime(2026, 5, 12),
        description: 'Pindah bulan',
      );

      final transaction = viewModel.monthTransactions.single;
      final success = await viewModel.saveTransaction(
        id: transaction.id,
        type: TransactionType.income,
        categoryId: incomeCategory.id,
        amount: 175000,
        transactionDate: DateTime(2026, 6, 12),
        description: 'Pindah bulan',
      );

      expect(success, isTrue);
      expect(viewModel.monthTransactions, isEmpty);
      expect(viewModel.summary.totalIncome, 0);
      expect(viewModel.summary.balance, 0);

      await viewModel.loadMonth(DateTime(2026, 6));
      expect(viewModel.monthTransactions, hasLength(1));
      expect(viewModel.summary.totalIncome, 175000);
      expect(viewModel.summary.balance, 175000);
    },
  );

  test('Repository menolak kategori yang jenisnya berbeda', () async {
    await expectLater(
      transactionRepository.create(
        categoryId: incomeCategory.id,
        type: TransactionType.expense,
        amount: 10000,
        transactionDate: DateTime(2026, 5, 5),
      ),
      throwsA(
        isA<AppException>().having(
          (error) => error.message,
          'message',
          contains('tidak sesuai dengan jenis transaksi'),
        ),
      ),
    );

    final persisted = await transactionRepository.getByMonth(2026, 5);
    expect(persisted, isEmpty);
  });
}