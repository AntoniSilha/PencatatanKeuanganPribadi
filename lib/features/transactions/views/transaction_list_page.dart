import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/transaction_type.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../../shared/widgets/month_selector.dart';
import '../../../shared/widgets/transaction_tile.dart';
import '../../categories/viewmodels/category_view_model.dart';
import '../models/transaction.dart';
import '../viewmodels/transaction_view_model.dart';
import 'transaction_actions.dart';
import 'transaction_form_page.dart';

class TransactionListPage extends StatefulWidget {
  const TransactionListPage({super.key});

  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TransactionViewModel>();
    final categoryViewModel = context.watch<CategoryViewModel>();
    final visibleTransactions = viewModel.visibleTransactions;
    final hasInitialError =
        !viewModel.hasLoaded && viewModel.errorMessage != null;
    final showInitialLoading =
        !viewModel.hasLoaded && viewModel.errorMessage == null;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Transaksi')),
      body: showInitialLoading
          ? const LoadingState(message: 'Memuat transaksi...')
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
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          _buildPeriodRow(context, viewModel),
                          const SizedBox(height: 12),
                          _buildFilterPanel(
                            context,
                            viewModel,
                            categoryViewModel,
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (viewModel.isLoading)
                    const SliverPadding(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: LinearProgressIndicator(minHeight: 3),
                      ),
                    ),
                  if (viewModel.errorMessage != null)
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                      sliver: SliverToBoxAdapter(
                        child: InlineErrorBanner(
                          message: viewModel.errorMessage!,
                          onRetry: () => viewModel.refresh(),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
                    sliver: SliverToBoxAdapter(
                      child: Text(
                        _buildResultCount(viewModel, visibleTransactions),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  if (viewModel.monthTransactions.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        child: EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: 'Belum ada transaksi',
                          message:
                              'Belum ada transaksi pada bulan ini. '
                              'Tambahkan transaksi pertama untuk mulai '
                              'mencatat keuanganmu.',
                          actionLabel: 'Tambah Transaksi',
                          onAction: () => _openForm(context),
                        ),
                      ),
                    )
                  else if (visibleTransactions.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        child: EmptyState(
                          icon: Icons.search_off_outlined,
                          title: 'Tidak ada hasil',
                          message:
                              'Tidak ada transaksi yang cocok dengan pencarian '
                              'atau filter yang aktif.',
                          actionLabel: 'Hapus filter',
                          onAction: () => _clearFilters(viewModel),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final transaction = visibleTransactions[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: TransactionTile(
                              transaction: transaction,
                              onEdit: () =>
                                  _openForm(context, transaction: transaction),
                              onDelete: () => confirmAndDeleteTransaction(
                                context,
                                transaction,
                              ),
                            ),
                          );
                        }, childCount: visibleTransactions.length),
                      ),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildPeriodRow(BuildContext context, TransactionViewModel viewModel) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            'Periode transaksi',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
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

  Widget _buildFilterPanel(
    BuildContext context,
    TransactionViewModel viewModel,
    CategoryViewModel categoryViewModel,
  ) {
    final categoryValue =
        categoryViewModel.categories.any(
          (category) => category.id == viewModel.categoryFilterId,
        )
        ? viewModel.categoryFilterId!
        : 0;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari keterangan transaksi',
              prefixIcon: const Icon(Icons.search),
              isDense: true,
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Hapus pencarian',
                      onPressed: () {
                        _searchController.clear();
                        viewModel.setSearchQuery('');
                        setState(() {});
                      },
                      icon: const Icon(Icons.close, size: 18),
                    ),
            ),
            onChanged: (value) {
              viewModel.setSearchQuery(value);
              setState(() {});
            },
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              ChoiceChip(
                label: const Text('Semua'),
                selected: viewModel.typeFilter == null,
                showCheckmark: false,
                onSelected: (_) => viewModel.setTypeFilter(null),
              ),
              ChoiceChip(
                label: const Text('Pemasukan'),
                selected: viewModel.typeFilter == TransactionType.income,
                showCheckmark: false,
                onSelected: (_) =>
                    viewModel.setTypeFilter(TransactionType.income),
              ),
              ChoiceChip(
                label: const Text('Pengeluaran'),
                selected: viewModel.typeFilter == TransactionType.expense,
                showCheckmark: false,
                onSelected: (_) =>
                    viewModel.setTypeFilter(TransactionType.expense),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<int>(
            initialValue: categoryValue,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'Kategori',
              isDense: true,
            ),
            items: <DropdownMenuItem<int>>[
              const DropdownMenuItem<int>(
                value: 0,
                child: Text('Semua kategori'),
              ),
              ...categoryViewModel.categories.map(
                (category) => DropdownMenuItem<int>(
                  value: category.id,
                  child: Text(category.name),
                ),
              ),
            ],
            onChanged: (value) {
              viewModel.setCategoryFilter(
                value == null || value == 0 ? null : value,
              );
            },
          ),
          if (viewModel.hasActiveFilters) ...<Widget>[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _clearFilters(viewModel),
                icon: const Icon(Icons.filter_alt_off_outlined, size: 18),
                label: const Text('Hapus filter'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _buildResultCount(
    TransactionViewModel viewModel,
    List<MoneyTransaction> visibleTransactions,
  ) {
    final total = viewModel.monthTransactions.length;
    if (viewModel.hasActiveFilters) {
      return 'Menampilkan ${visibleTransactions.length} dari $total transaksi '
          'pada ${DateFormatter.formatMonthYear(viewModel.selectedMonth)}';
    }
    return '$total transaksi pada '
        '${DateFormatter.formatMonthYear(viewModel.selectedMonth)}';
  }

  void _clearFilters(TransactionViewModel viewModel) {
    _searchController.clear();
    viewModel.clearFilters();
    setState(() {});
  }

  void _openForm(BuildContext context, {MoneyTransaction? transaction}) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormPage(transaction: transaction),
      ),
    );
  }
}
