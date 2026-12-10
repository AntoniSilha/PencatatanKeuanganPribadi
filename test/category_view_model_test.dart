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
  late CategoryViewModel viewModel;

  setUp(() async {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      databasePath: ':memory:',
    );
    await database.database;
    repository = CategoryRepository(database);
    viewModel = CategoryViewModel(repository);
    await viewModel.load();
  });

  tearDown(() async {
    viewModel.dispose();
    await database.close();
  });

  test('load mengisi daftar dan state awal', () {
    expect(viewModel.hasLoaded, isTrue);
    expect(viewModel.isLoading, isFalse);
    expect(viewModel.categories, isNotEmpty);
    expect(viewModel.incomeCategories, isNotEmpty);
    expect(viewModel.expenseCategories, isNotEmpty);
  });

  test('createCategory menambah data dan success message', () async {
    final success = await viewModel.createCategory(
      name: 'Kategori VM',
      type: TransactionType.expense,
    );

    expect(success, isTrue);
    expect(viewModel.isSaving, isFalse);
    expect(
      viewModel.categories.any((category) => category.name == 'Kategori VM'),
      isTrue,
    );
    expect(viewModel.successMessage, contains('berhasil'));
    expect(viewModel.errorMessage, isNull);
  });

  test('duplikat mengisi error dan tidak menambah data', () async {
    await viewModel.createCategory(
      name: 'Kategori Ganda',
      type: TransactionType.expense,
    );
    final before = viewModel.categories.length;

    final success = await viewModel.createCategory(
      name: 'kategori ganda',
      type: TransactionType.expense,
    );

    expect(success, isFalse);
    expect(viewModel.categories.length, before);
    expect(viewModel.errorMessage, contains('sudah ada'));
  });

  test('deleteCategory kategori terpakai gagal dengan pesan', () async {
    final category = await repository.create(
      name: 'Kategori VM Terpakai',
      type: TransactionType.expense,
    );
    final db = await database.database;
    final now = DateTime.now().toIso8601String();
    await db.insert('transactions', <String, Object?>{
      'category_id': category.id,
      'type': 'expense',
      'amount': 15000,
      'description': null,
      'transaction_date': '2026-05-03',
      'created_at': now,
      'updated_at': now,
    });
    await viewModel.load();

    final success = await viewModel.deleteCategory(category.id);

    expect(success, isFalse);
    expect(viewModel.errorMessage, contains('masih digunakan'));
    expect(viewModel.categories.any((item) => item.id == category.id), isTrue);
  });
}
