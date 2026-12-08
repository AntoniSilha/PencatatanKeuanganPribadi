import '../../../core/models/transaction_type.dart';
import '../../../core/utils/date_formatter.dart';

/// Data transaksi pemasukan atau pengeluaran.
class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.type,
    required this.amount,
    required this.description,
    required this.transactionDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int categoryId;
  final String categoryName;
  final TransactionType type;
  final int amount;
  final String? description;
  final DateTime transactionDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory MoneyTransaction.fromMap(Map<String, Object?> map) {
    return MoneyTransaction(
      id: map['id']! as int,
      categoryId: map['category_id']! as int,
      categoryName: (map['category_name'] as String?) ?? 'Tanpa kategori',
      type: TransactionType.fromDatabase(map['type']! as String),
      amount: (map['amount']! as num).toInt(),
      description: map['description'] as String?,
      transactionDate: DateTime.parse(map['transaction_date']! as String),
      createdAt: DateTime.parse(map['created_at']! as String),
      updatedAt: DateTime.parse(map['updated_at']! as String),
    );
  }

  factory MoneyTransaction.fromDatabase(
    Map<String, Object?> map, {
    required String categoryName,
  }) {
    return MoneyTransaction.fromMap(<String, Object?>{
      ...map,
      'category_name': categoryName,
    });
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'category_id': categoryId,
      'type': type.dbValue,
      'amount': amount,
      'description': description,
      'transaction_date': DateFormatter.toDatabaseDate(transactionDate),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  MoneyTransaction copyWith({
    int? id,
    int? categoryId,
    String? categoryName,
    TransactionType? type,
    int? amount,
    String? description,
    DateTime? transactionDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MoneyTransaction(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      transactionDate: transactionDate ?? this.transactionDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
