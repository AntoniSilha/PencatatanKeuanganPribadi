import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/transaction_type.dart';

class AppDatabase {
  AppDatabase({DatabaseFactory? factory, this.databasePath})
      : _factory = factory ?? databaseFactory;

  static const String databaseFileName = 'duitin.db';
  static const int _databaseVersion = 1;

  static final AppDatabase instance = AppDatabase();

  final DatabaseFactory _factory;
  final String? databasePath;
  Database? _database;
  Future<Database>? _openingDatabase;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null) {
      return existing;
    }

    final opening = _openingDatabase;
    if (opening != null) {
      return opening;
    }

    final future = _open();
    _openingDatabase = future;
    try {
      final opened = await future;
      _database = opened;
      return opened;
    } finally {
      _openingDatabase = null;
    }
  }

  Future<Database> _open() async {
    final resolvedPath =
        databasePath ?? path.join(await getDatabasesPath(), databaseFileName);

    return _factory.openDatabase(
      resolvedPath,
      options: OpenDatabaseOptions(
        version: _databaseVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON');
        },
        onCreate: _onCreate,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL COLLATE NOCASE,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE (name, type)
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        amount INTEGER NOT NULL CHECK (amount > 0),
        description TEXT,
        transaction_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id)
          REFERENCES categories(id)
          ON UPDATE CASCADE
          ON DELETE RESTRICT
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_transactions_date
        ON transactions(transaction_date)
    ''');

    await db.execute('''
      CREATE INDEX idx_transactions_category
        ON transactions(category_id)
    ''');

    await db.execute('''
      CREATE TRIGGER trg_transactions_type_match_insert
      BEFORE INSERT ON transactions
      FOR EACH ROW
      BEGIN
        SELECT CASE
          WHEN (SELECT type FROM categories WHERE id = NEW.category_id) IS NULL
            THEN RAISE(ABORT, 'category_not_found')
          WHEN (SELECT type FROM categories WHERE id = NEW.category_id)
               <> NEW.type
            THEN RAISE(ABORT, 'category_type_mismatch')
        END;
      END
    ''');

    await db.execute('''
      CREATE TRIGGER trg_transactions_type_match_update
      BEFORE UPDATE ON transactions
      FOR EACH ROW
      BEGIN
        SELECT CASE
          WHEN (SELECT type FROM categories WHERE id = NEW.category_id) IS NULL
            THEN RAISE(ABORT, 'category_not_found')
          WHEN (SELECT type FROM categories WHERE id = NEW.category_id)
               <> NEW.type
            THEN RAISE(ABORT, 'category_type_mismatch')
        END;
      END
    ''');

    await db.execute('''
      CREATE TRIGGER trg_categories_type_update_guard
      BEFORE UPDATE OF type ON categories
      FOR EACH ROW
      WHEN OLD.type <> NEW.type
        AND EXISTS (
          SELECT 1 FROM transactions WHERE category_id = OLD.id
        )
      BEGIN
        SELECT RAISE(ABORT, 'category_type_in_use');
      END
    ''');

    await _seedDefaultCategories(db);
  }

  Future<void> _seedDefaultCategories(Database db) async {
    final now = DateTime.now().toIso8601String();
    final seeded = <TransactionType, List<String>>{
      TransactionType.income: const ['Gaji', 'Uang Saku', 'Bonus', 'Lainnya'],
      TransactionType.expense: const [
        'Makanan',
        'Transportasi',
        'Pendidikan',
        'Belanja',
        'Kesehatan',
        'Lainnya',
      ],
    };

    final batch = db.batch();
    for (final entry in seeded.entries) {
      for (final name in entry.value) {
        batch.insert('categories', <String, Object?>{
          'name': name,
          'type': entry.key.dbValue,
          'created_at': now,
          'updated_at': now,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    }
    await batch.commit(noResult: true);
  }

  Future<void> close() async {
    final current = _database;
    _database = null;
    _openingDatabase = null;
    if (current != null) {
      await current.close();
    }
  }
}