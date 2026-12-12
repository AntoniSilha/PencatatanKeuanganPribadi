import 'package:duitin/core/database/app_database.dart';
import 'package:duitin/core/models/transaction_type.dart';
import 'package:duitin/core/theme/app_theme.dart';
import 'package:duitin/features/categories/repositories/category_repository.dart';
import 'package:duitin/features/categories/viewmodels/category_view_model.dart';
import 'package:duitin/features/transactions/repositories/transaction_repository.dart';
import 'package:duitin/features/transactions/viewmodels/transaction_view_model.dart';
import 'package:duitin/features/transactions/views/transaction_actions.dart';
import 'package:duitin/features/transactions/views/transaction_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late TransactionViewModel viewModel;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: ':memory:',
    );

    await database.database;

    final categoryRepository = CategoryRepository(database);

    final transactionRepository = TransactionRepository(
      database,
      categoryRepository,
    );

    final income = await categoryRepository.create(
      name: 'Gaji Widget',
      type: TransactionType.income,
    );

    final expense = await categoryRepository.create(
      name: 'Makan Widget',
      type: TransactionType.expense,
    );

    await transactionRepository.create(
      categoryId: income.id,
      type: TransactionType.income,
      amount: 500000,
      description: 'Gaji Mei',
      transactionDate: DateTime(2026, 5, 1),
    );

    await transactionRepository.create(
      categoryId: expense.id,
      type: TransactionType.expense,
      amount: 40000,
      description: 'Makan malam',
      transactionDate: DateTime(2026, 5, 2),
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

  testWidgets('pencarian menyaring daftar tanpa mengubah ringkasan', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CategoryViewModel>(
            create: (_) =>
                CategoryViewModel(CategoryRepository(database))..load(),
          ),
          ChangeNotifierProvider<TransactionViewModel>.value(value: viewModel),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const TransactionListPage(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Gaji Mei'), findsOneWidget);
    expect(find.text('Makan malam'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'makan');

    await tester.pumpAndSettle();

    expect(find.text('Makan malam'), findsOneWidget);
    expect(find.text('Gaji Mei'), findsNothing);

    expect(viewModel.summary.totalIncome, 500000);
    expect(viewModel.summary.totalExpense, 40000);
  });

  testWidgets('hapus transaksi meminta konfirmasi dan memperbarui daftar', (
    tester,
  ) async {
    final transaction = viewModel.monthTransactions.first;

    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionViewModel>.value(
        value: viewModel,
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Builder(
              builder: (context) {
                return ElevatedButton(
                  onPressed: () =>
                      confirmAndDeleteTransaction(context, transaction),
                  child: const Text('Hapus uji'),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Hapus uji'));
    await tester.pumpAndSettle();

    expect(find.text('Hapus transaksi?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Tunggu bertahap sampai operasi delete + reload SQLite benar-benar selesai
    for (var i = 0; i < 10 && viewModel.monthTransactions.length > 1; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
    }

    await tester.pump(const Duration(seconds: 5));

    expect(
      viewModel.monthTransactions,
      hasLength(1),
      reason: 'Error ViewModel: ${viewModel.errorMessage}',
    );
    expect(
      viewModel.monthTransactions.any((item) => item.id == transaction.id),
      isFalse,
    );
  });
}
