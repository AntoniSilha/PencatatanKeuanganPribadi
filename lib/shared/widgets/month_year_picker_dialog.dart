import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/date_formatter.dart';

Future<DateTime?> showMonthYearPickerDialog(
  BuildContext context,
  DateTime initialDate,
) {
  return showDialog<DateTime>(
    context: context,
    builder: (dialogContext) {
      return MonthYearPickerDialog(initialDate: initialDate);
    },
  );
}

class MonthYearPickerDialog extends StatefulWidget {
  const MonthYearPickerDialog({super.key, required this.initialDate});

  final DateTime initialDate;

  @override
  State<MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<MonthYearPickerDialog> {
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    _year = widget.initialDate.year;
    _month = widget.initialDate.month;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: const Text('Pilih bulan dan tahun'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                IconButton(
                  onPressed: () => setState(() => _year--),
                  icon: const Icon(Icons.chevron_left),
                  tooltip: 'Tahun sebelumnya',
                ),
                Text(
                  '$_year',
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                IconButton(
                  onPressed: () => setState(() => _year++),
                  icon: const Icon(Icons.chevron_right),
                  tooltip: 'Tahun berikutnya',
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List<Widget>.generate(12, (index) {
                final month = index + 1;
                final isSelected = month == _month;
                return SizedBox(
                  width: 92,
                  height: 42,
                  child: Material(
                    color: isSelected
                        ? colorScheme.primary
                        : AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _month = month),
                      child: Center(
                        child: Text(
                          DateFormatter.monthName(month),
                          style: TextStyle(
                            color: isSelected
                                ? colorScheme.onPrimary
                                : AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.of(context).pop(DateTime(_year, _month)),
          child: const Text('Pilih'),
        ),
      ],
    );
  }
}
