class DateFormatter {
  const DateFormatter._();

  static const List<String> _monthNames = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static const List<String> _shortMonthNames = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String monthName(int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Bulan harus 1-12.');
    }
    return _monthNames[month - 1];
  }

  static String shortMonthName(int month) {
    if (month < 1 || month > 12) {
      throw ArgumentError.value(month, 'month', 'Bulan harus 1-12.');
    }
    return _shortMonthNames[month - 1];
  }

  static String formatFull(DateTime date) {
    return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
  }

  static String formatShort(DateTime date) {
    return '${date.day} ${_shortMonthNames[date.month - 1]} ${date.year}';
  }

  static String formatMonthYear(DateTime date) {
    return '${_monthNames[date.month - 1]} ${date.year}';
  }

  static String toDatabaseDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  static DateTime firstDayOfMonth(DateTime date) {
    return DateTime(date.year, date.month);
  }
}