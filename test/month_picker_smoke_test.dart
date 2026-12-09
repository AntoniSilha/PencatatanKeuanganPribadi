import 'package:duitin/core/theme/app_theme.dart';
import 'package:duitin/shared/widgets/month_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pemilih bulan membuka dialog dan mengembalikan bulan', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    DateTime? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('id', 'ID'),
        home: Scaffold(
          body: Center(
            child: MonthSelector(
              selectedMonth: DateTime(2026, 12),
              onChanged: (value) => picked = value,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(MonthSelector));
    await tester.pumpAndSettle();

    expect(find.text('Pilih bulan dan tahun'), findsOneWidget);

    await tester.tap(find.text('Januari'));
    await tester.tap(find.text('Pilih'));
    await tester.pumpAndSettle();

    expect(picked, DateTime(2026, 1));
  });
}
