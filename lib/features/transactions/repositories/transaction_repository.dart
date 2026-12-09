import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/utils/date_formatter.dart';
import '../../categories/repositories/category_repository.dart';
import '../models/monthly_summary.dart';
import '../models/transaction.dart';

class TransactionRepository {
  TransactionRepository(this._database, this._categoryRepository);

  static const String _table = 'transactions';
  static const String _selectWithCategory = '''
    SELECT
      t.id,
      t.category_id,
      t.type,
      t.amount,
      t.description,
      t.transaction_date,
      t.created_at,
      t.updated_at,
      c.name AS category_name
    FROM transactions t
    INNER JOIN categories c ON c.id = t.category_id
  ''';

  final AppDatabase _database;
  final CategoryRepository _categoryRepository;

  Future<List<MoneyTransaction>> getByMonth(int year, int month) async {
    final start = DateFormatter.toDatabaseDate(DateTime(year, month));
    final end = DateFormatter.toDatabaseDate(DateTime(year, month + 1));

    try {
      final db = await _database.database;
      final rows = await db.rawQuery(
        '$_selectWithCategory '
        'WHERE t.transaction_date >= ? AND t.transaction_date < ? '
        'ORDER BY t.transaction_date DESC, t.id DESC',
        [start, end],
      );
      return rows.map(MoneyTransaction.fromMap).toList();
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Transaksi gagal dimuat. Silakan coba lagi.',
      );
    }
  }

  Future<MoneyTransaction?> getById(int id) async {
    try {
      final db = await _database.database;
      final rows = await db.rawQuery(
        '$_selectWithCategory WHERE t.id = ? LIMIT 1',
        [id],
      );
      if (rows.isEmpty) {
        return null;
      }
      return MoneyTransaction.fromMap(rows.first);
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Transaksi gagal dimuat. Silakan coba lagi.',
      );
    }
  }

  Future<MonthlySummary> getMonthlySummary(int year, int month) async {
    final start = DateFormatter.toDatabaseDate(DateTime(year, month));
    final end = DateFormatter.toDatabaseDate(DateTime(year, month + 1));

    try {
      final db = await _database.database;
      final rows = await db.rawQuery(
        '''
        SELECT
          COALESCE(SUM(CASE WHEN type = 'income' THEN amount ELSE 0 END), 0)
            AS total_income,
          COALESCE(SUM(CASE WHEN type = 'expense' THEN amount ELSE 0 END), 0)
            AS total_expense
        FROM $_table
        WHERE transaction_date >= ? AND transaction_date < ?
        ''',
        [start, end],
      );

      if (rows.isEmpty) {
        return MonthlySummary.zero;
      }

      return MonthlySummary(
        totalIncome: (rows.first['total_income'] as num?)?.toInt() ?? 0,
        totalExpense: (rows.first['total_expense'] as num?)?.toInt() ?? 0,
      );
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Ringkasan bulanan gagal dimuat. Silakan coba lagi.',
      );
    }
  }

  AppException _mapDatabaseException(
    DatabaseException error, {
    required String fallback,
  }) {
    final message = error.toString();

    if (message.contains('category_type_mismatch')) {
      return AppException(
        'Kategori yang dipilih tidak sesuai dengan jenis transaksi.',
        cause: error,
      );
    }
    if (message.contains('category_not_found')) {
      return AppException('Kategori tidak ditemukan.', cause: error);
    }
    if (message.contains('FOREIGN KEY constraint failed')) {
      return AppException('Kategori tidak ditemukan.', cause: error);
    }
    if (message.contains('amount > 0') ||
        message.contains('CHECK constraint failed')) {
      return AppException(
        'Nominal transaksi harus lebih besar dari nol.',
        cause: error,
      );
    }

    return AppException(fallback, cause: error);
  }
}
