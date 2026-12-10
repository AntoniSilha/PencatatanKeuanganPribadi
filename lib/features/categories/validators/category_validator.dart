class CategoryValidator {
  const CategoryValidator._();

  static String? validateName(String? raw) {
    final name = raw?.trim() ?? '';
    if (name.isEmpty) {
      return 'Nama kategori wajib diisi.';
    }
    return null;
  }
}
