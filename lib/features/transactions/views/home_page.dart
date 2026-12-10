import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/month_selector.dart';
import '../../../shared/widgets/summary_card.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../categories/views/category_page.dart';
import '../models/transaction.dart';
import '../viewmodels/transaction_view_model.dart';
import 'transaction_actions.dart';
import 'transaction_form_page.dart';
import 'transaction_list_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TransactionViewModel>();
    final hasInitialError =
        !viewModel.hasLoaded && viewModel.errorMessage != null;
    final showInitialLoading =
        !viewModel.hasLoaded && viewModel.errorMessage == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Duitin'),
        actions: <Widget>[
          IconButton(
            onPressed: () => _openCategoryPage(context),
            tooltip: 'Kelola kategori',
            icon: const Icon(Icons.category_outlined),
          ),
          IconButton(
            onPressed: () => _openTransactionList(context),
            tooltip: 'Daftar transaksi',
            icon: const Icon(Icons.receipt_long_outlined),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: showInitialLoading
          ? const LoadingState(message: 'Memuat ringkasan...')
          : hasInitialError
          ? ErrorState(
              message: viewModel.errorMessage!,
              onRetry: () => viewModel.refresh(),
            )
          : RefreshIndicator(
              onRefresh: () => viewModel.refresh(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 120),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(<Widget>[
                        _buildHeader(context, viewModel),
                        if (viewModel.isLoading) ...<Widget>[
                          const SizedBox(height: 12),
                          const LinearProgressIndicator(minHeight: 3),
                        ],
                        if (viewModel.errorMessage != null) ...<Widget>[
                          const SizedBox(height: 12),
                          InlineErrorBanner(
                            message: viewModel.errorMessage!,
                            onRetry: () => viewModel.refresh(),
                          ),
                        ],
                        const SizedBox(height: 18),
                        SummaryCard(
                          title: 'Saldo bulan ini',
                          amount: CurrencyFormatter.format(
                            viewModel.summary.balance,
                          ),
                          icon: Icons.account_balance_wallet_outlined,
                          accentColor: AppColors.balance,
                          backgroundColor: AppColors.balanceSoft,
                          isPrimary: true,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: SummaryCard(
                                title: 'Pemasukan',
                                amount: CurrencyFormatter.format(
                                  viewModel.summary.totalIncome,
                                ),
                                icon: Icons.south_west_rounded,
                                accentColor: AppColors.income,
                                backgroundColor: AppColors.incomeSoft,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: SummaryCard(
                                title: 'Pengeluaran',
                                amount: CurrencyFormatter.format(
                                  viewModel.summary.totalExpense,
                                ),
                                icon: Icons.north_east_rounded,
                                accentColor: AppColors.expense,
                                backgroundColor: AppColors.expenseSoft,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        _buildTransactionHeader(context, viewModel),
                        const SizedBox(height: 10),
                        if (viewModel.monthTransactions.isEmpty)
                          EmptyState(
                            icon: Icons.receipt_long_outlined,
                            title: 'Belum ada transaksi',
                            message:
                                'Belum ada transaksi pada bulan ini. '
                                'Tambahkan pemasukan atau pengeluaran pertama '
                                'untuk melihat ringkasannya.',
                            actionLabel: 'Tambah Transaksi',
                            onAction: () => _openTransactionForm(context),
                          )
                        else
                          ...viewModel.monthTransactions.map(
                            (transaction) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: TransactionTile(
                                transaction: transaction,
                                onEdit: () => _openTransactionForm(
                                  context,
                                  transaction: transaction,
                                ),
                                onDelete: () => confirmAndDeleteTransaction(
                                  context,
                                  transaction,
                                ),
                              ),
                            ),
                          ),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openTransactionForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, TransactionViewModel viewModel) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Ringkasan',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 3),
              Text(
                'Keuanganmu bulan ini',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        MonthSelector(
          selectedMonth: viewModel.selectedMonth,
          onChanged: viewModel.loadMonth,
        ),
      ],
    );
  }

  Widget _buildTransactionHeader(
    BuildContext context,
    TransactionViewModel viewModel,
  ) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'Transaksi',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (viewModel.monthTransactions.isNotEmpty)
          TextButton(
            onPressed: () => _openTransactionList(context),
            child: const Text('Lihat semua'),
          ),
      ],
    );
  }

  void _openTransactionForm(
    BuildContext context, {
    MoneyTransaction? transaction,
  }) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormPage(transaction: transaction),
      ),
    );
  }

  void _openTransactionList(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => const TransactionListPage()),
    );
  }

  void _openCategoryPage(BuildContext context) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => const CategoryPage()));
  }
}
