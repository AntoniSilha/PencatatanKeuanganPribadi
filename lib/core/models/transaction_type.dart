import '../errors/app_exception.dart';

enum TransactionType {
  income('income', 'Pemasukan'),
  expense('expense', 'Pengeluaran');

  const TransactionType(this.dbValue, this.label);

  final String dbValue;

  final String label;

  static TransactionType fromDatabase(String value) {
    for (final type in TransactionType.values) {
      if (type.dbValue == value) {
        return type;
      }
    }
    throw const AppException('Jenis transaksi pada data tidak dikenali.');
  }
}
