import '../models/transaction_type.dart';

class CurrencyFormatter {
  const CurrencyFormatter._();

  static String format(int amount) {
    final isNegative = amount < 0;
    final digits = amount.abs().toString();
    final buffer = StringBuffer();

    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        buffer.write('.');
      }
      buffer.write(digits[index]);
    }

    return '${isNegative ? '-' : ''}Rp$buffer';
  }

  static String formatSigned(int amount, TransactionType type) {
    final sign = type == TransactionType.income ? '+' : '-';
    return '$sign${format(amount.abs())}';
  }
}