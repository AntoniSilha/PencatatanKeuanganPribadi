import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/models/transaction_type.dart';
import '../models/category.dart';

class CategoryRepository {
  CategoryRepository(this._database);

  static const String _table = 'categories';
  static const String _transactionTable = 'transactions';

  final AppDatabase _database;

  Future<List<Category>> getAll() async {
    try {
      final db = await _database.database;
      final rows = await db.query(_table, orderBy: 'name COLLATE NOCASE ASC');
      return rows.map(Category.fromMap).toList(growable: false);
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Kategori gagal dimuat. Silakan coba lagi.',
      );
    }
  }

  Future<List<Category>> getByType(TransactionType type) async {
    try {
      final db = await _database.database;
      final rows = await db.query(
        _table,
        where: 'type = ?',
        whereArgs: <Object?>[type.dbValue],
        orderBy: 'name COLLATE NOCASE ASC',
      );
      return rows.map(Category.fromMap).toList(growable: false);
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Kategori gagal dimuat. Silakan coba lagi.',
      );
    }
  }

  Future<Category?> getById(int id) async {
    try {
      final db = await _database.database;
      final rows = await db.query(
        _table,
        where: 'id = ?',
        whereArgs: <Object?>[id],
        limit: 1,
      );
      if (rows.isEmpty) {
        return null;
      }
      return Category.fromMap(rows.first);
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Kategori gagal dimuat. Silakan coba lagi.',
      );
    }
  }

  Future<Category> create({
    required String name,
    required TransactionType type,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const AppException('Nama kategori wajib diisi.');
    }

    try {
      final db = await _database.database;
      await _ensureUniqueName(db, name: trimmedName, type: type);

      final now = DateTime.now();
      final id = await db.insert(_table, <String, Object?>{
        'name': trimmedName,
        'type': type.dbValue,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      });

      final created = await getById(id);
      if (created == null) {
        throw const AppException(
          'Kategori berhasil disimpan tetapi gagal dimuat kembali.',
        );
      }
      return created;
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Kategori gagal disimpan. Silakan coba lagi.',
      );
    }
  }

  Future<Category> update({
    required int id,
    required String name,
    TransactionType? type,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const AppException('Nama kategori wajib diisi.');
    }

    try {
      final db = await _database.database;
      final existing = await getById(id);
      if (existing == null) {
        throw const AppException('Kategori tidak ditemukan.');
      }

      final newType = type ?? existing.type;
      if (newType != existing.type) {
        final usage = await countTransactions(id);
        if (usage > 0) {
          throw const AppException(
            'Jenis kategori tidak dapat diubah karena kategori ini masih '
            'digunakan oleh transaksi.',
          );
        }
      }

      await _ensureUniqueName(
        db,
        name: trimmedName,
        type: newType,
        excludeId: id,
      );

      final updated = await db.update(
        _table,
        <String, Object?>{
          'name': trimmedName,
          'type': newType.dbValue,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );

      if (updated == 0) {
        throw const AppException('Kategori tidak ditemukan.');
      }

      final result = await getById(id);
      if (result == null) {
        throw const AppException('Kategori tidak ditemukan.');
      }
      return result;
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Kategori gagal diperbarui. Silakan coba lagi.',
      );
    }
  }

  Future<void> delete(int id) async {
    try {
      final db = await _database.database;
      final existing = await getById(id);
      if (existing == null) {
        throw const AppException('Kategori tidak ditemukan.');
      }

      final usage = await countTransactions(id);
      if (usage > 0) {
        throw const AppException(
          'Kategori ini masih digunakan oleh transaksi sehingga tidak dapat '
          'dihapus.',
        );
      }

      final deleted = await db.delete(
        _table,
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      if (deleted == 0) {
        throw const AppException('Kategori tidak ditemukan.');
      }
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Kategori gagal dihapus. Silakan coba lagi.',
      );
    }
  }

  Future<int> countTransactions(int categoryId) async {
    try {
      final db = await _database.database;
      final rows = await db.rawQuery(
        'SELECT COUNT(*) AS total FROM $_transactionTable '
        'WHERE category_id = ?',
        <Object?>[categoryId],
      );
      return (rows.first['total'] as num?)?.toInt() ?? 0;
    } on DatabaseException catch (error) {
      throw _mapDatabaseException(
        error,
        fallback: 'Jumlah transaksi kategori gagal dimuat.',
      );
    }
  }

  Future<void> _ensureUniqueName(
    Database db, {
    required String name,
    required TransactionType type,
    int? excludeId,
  }) async {
    final where = StringBuffer('type = ? AND name = ? COLLATE NOCASE');
    final whereArgs = <Object?>[type.dbValue, name];

    if (excludeId != null) {
      where.write(' AND id <> ?');
      whereArgs.add(excludeId);
    }

    final duplicate = await db.query(
      _table,
      columns: <String>['id'],
      where: where.toString(),
      whereArgs: whereArgs,
      limit: 1,
    );

    if (duplicate.isNotEmpty) {
      throw AppException(
        'Kategori "$name" sudah ada pada jenis ${type.label}.',
      );
    }
  }

  AppException _mapDatabaseException(
    DatabaseException error, {
    required String fallback,
  }) {
    final message = error.toString();

    if (message.contains('UNIQUE constraint failed')) {
      return AppException(
        'Nama kategori sudah digunakan pada jenis yang sama.',
        cause: error,
      );
    }
    if (message.contains('FOREIGN KEY constraint failed')) {
      return AppException(
        'Kategori ini masih digunakan oleh transaksi sehingga tidak dapat '
        'dihapus.',
        cause: error,
      );
    }
    if (message.contains('category_type_in_use')) {
      return AppException(
        'Jenis kategori tidak dapat diubah karena kategori ini masih '
        'digunakan oleh transaksi.',
        cause: error,
      );
    }

    return AppException(fallback, cause: error);
  }
}
