class MonthlySummary {
  const MonthlySummary({required this.totalIncome, required this.totalExpense});

  static const MonthlySummary zero = MonthlySummary(
    totalIncome: 0,
    totalExpense: 0,
  );

  final int totalIncome;
  final int totalExpense;

  int get balance => totalIncome - totalExpense;
}
