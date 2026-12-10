import 'package:duitin/core/models/transaction_type.dart';
import 'package:duitin/features/transactions/models/transaction.dart';
import 'package:duitin/shared/widgets/summary_card.dart';
import 'package:duitin/shared/widgets/transaction_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('TransactionTile menampilkan label jenis dan nominal Rupiah', (
      tester,
      ) async {
    final transaction = MoneyTransaction(
      id: 1,
      categoryId: 1,
      categoryName: 'Makanan',
      type: TransactionType.expense,
      amount: 50000,
      description: 'Makan siang',
      transactionDate: DateTime(2026, 5, 2),
      createdAt: DateTime(2026, 5, 2),
      updatedAt: DateTime(2026, 5, 2),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: TransactionTile(transaction: transaction),
          ),
        ),
      ),
    );

    expect(find.text('Makanan'), findsOneWidget);
    expect(find.text('Pengeluaran'), findsOneWidget);
    expect(find.text('Makan siang'), findsOneWidget);
    expect(find.text('2 Mei 2026'), findsOneWidget);
    expect(find.text('-Rp50.000'), findsOneWidget);
  });

  testWidgets('SummaryCard menampilkan judul dan nominal', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SummaryCard(
            title: 'Saldo bulan ini',
            amount: 'Rp1.250.000',
            icon: Icons.account_balance_wallet_outlined,
            accentColor: Colors.teal,
            backgroundColor: Colors.white,
          ),
        ),
      ),
    );

    expect(find.text('Saldo bulan ini'), findsOneWidget);
    expect(find.text('Rp1.250.000'), findsOneWidget);
  });
}
