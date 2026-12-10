/// Validasi nominal yang dipakai form dan dapat diuji terpisah.
class TransactionValidator {
  const TransactionValidator._();

  static final RegExp _amountPattern = RegExp(r'^-?\d+$');

  static String? validateAmount(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) {
      return 'Nominal wajib diisi.';
    }

    final normalized = value.replaceAll('.', '').replaceAll(' ', '');
    if (!_amountPattern.hasMatch(normalized)) {
      return 'Nominal harus berupa angka.';
    }

    final amount = int.tryParse(normalized);
    if (amount == null) {
      return 'Nominal terlalu besar.';
    }
    if (amount <= 0) {
      return 'Nominal harus lebih besar dari nol.';
    }
    return null;
  }

  static int? parseAmount(String? raw) {
    if (validateAmount(raw) != null) {
      return null;
    }
    final normalized = raw!.trim().replaceAll('.', '').replaceAll(' ', '');
    return int.tryParse(normalized);
  }

  static String? validateCategoryId(int? categoryId) {
    if (categoryId == null) {
      return 'Kategori wajib dipilih.';
    }
    return null;
  }
}
