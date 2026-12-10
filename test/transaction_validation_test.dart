import 'package:uas_flutter/features/transactions/validators/transaction_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validasi nominal transaksi', () {
    test('menolak nominal kosong atau hanya spasi', () {
      expect(TransactionValidator.validateAmount(''), 'Nominal wajib diisi.');
      expect(
        TransactionValidator.validateAmount('   '),
        'Nominal wajib diisi.',
      );
      expect(TransactionValidator.parseAmount(''), isNull);
    });

    test('menolak input yang bukan angka', () {
      expect(
        TransactionValidator.validateAmount('abc'),
        'Nominal harus berupa angka.',
      );
      expect(
        TransactionValidator.validateAmount('12abc'),
        'Nominal harus berupa angka.',
      );
      expect(
        TransactionValidator.validateAmount('12,5'),
        'Nominal harus berupa angka.',
      );
      expect(TransactionValidator.parseAmount('abc'), isNull);
    });

    test('menolak nominal nol', () {
      expect(
        TransactionValidator.validateAmount('0'),
        'Nominal harus lebih besar dari nol.',
      );
      expect(TransactionValidator.parseAmount('0'), isNull);
    });

    test('menolak nominal negatif', () {
      expect(
        TransactionValidator.validateAmount('-5000'),
        'Nominal harus lebih besar dari nol.',
      );
      expect(TransactionValidator.parseAmount('-5000'), isNull);
    });

    test('menerima nominal positif dan mem-parse nilainya', () {
      expect(TransactionValidator.validateAmount('250000'), isNull);
      expect(TransactionValidator.parseAmount('250000'), 250000);

      expect(TransactionValidator.validateAmount('250.000'), isNull);
      expect(TransactionValidator.parseAmount('250.000'), 250000);
    });

    test('menolak kategori yang belum dipilih', () {
      expect(
        TransactionValidator.validateCategoryId(null),
        'Kategori wajib dipilih.',
      );
      expect(TransactionValidator.validateCategoryId(1), isNull);
    });
  });
}
