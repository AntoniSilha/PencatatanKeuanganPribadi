import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/transaction_type.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/error_state.dart';
import '../../../shared/widgets/loading_state.dart';
import '../../transactions/viewmodels/transaction_view_model.dart';
import '../models/category.dart';
import '../viewmodels/category_view_model.dart';
import 'category_form_dialog.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<CategoryViewModel>();
    final hasInitialError =
        !viewModel.hasLoaded && viewModel.errorMessage != null;
    final showInitialLoading =
        !viewModel.hasLoaded && viewModel.errorMessage == null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kategori'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.balance,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.balance,
          tabs: const <Widget>[
            Tab(text: 'Pemasukan'),
            Tab(text: 'Pengeluaran'),
          ],
        ),
      ),
      body: showInitialLoading
          ? const LoadingState(message: 'Memuat kategori...')
          : hasInitialError
          ? ErrorState(
              message: viewModel.errorMessage!,
              onRetry: viewModel.load,
            )
          : Column(
              children: <Widget>[
                if (viewModel.isLoading)
                  const LinearProgressIndicator(minHeight: 3),
                if (viewModel.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: InlineErrorBanner(
                      message: viewModel.errorMessage!,
                      onRetry: viewModel.load,
                    ),
                  ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: <Widget>[
                      _buildCategoryList(
                        context,
                        viewModel,
                        TransactionType.income,
                      ),
                      _buildCategoryList(
                        context,
                        viewModel,
                        TransactionType.expense,
                      ),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addCategory(
          _tabController.index == 0
              ? TransactionType.income
              : TransactionType.expense,
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Kategori'),
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    CategoryViewModel viewModel,
    TransactionType type,
  ) {
    final categories = type == TransactionType.income
        ? viewModel.incomeCategories
        : viewModel.expenseCategories;

    if (categories.isEmpty) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: <Widget>[
          EmptyState(
            icon: type == TransactionType.income
                ? Icons.south_west_rounded
                : Icons.north_east_rounded,
            title: 'Belum ada kategori ${type.label.toLowerCase()}',
            message:
                'Tambahkan kategori ${type.label.toLowerCase()} agar dapat '
                'digunakan saat mencatat transaksi.',
            actionLabel: 'Tambah Kategori',
            onAction: () => _addCategory(type),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 120),
      itemCount: categories.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final category = categories[index];
        return _CategoryTile(
          category: category,
          onEdit: () => _editCategory(category),
          onDelete: () => _deleteCategory(category),
        );
      },
    );
  }

  Future<void> _addCategory(TransactionType defaultType) async {
    final result = await showCategoryFormDialog(
      context,
      initialType: defaultType,
    );
    if (result == null || !mounted) {
      return;
    }

    final viewModel = context.read<CategoryViewModel>();
    final success = await viewModel.createCategory(
      name: result.name,
      type: result.type,
    );
    if (!mounted) {
      return;
    }

    showAppSnackBar(
      context,
      success
          ? (viewModel.successMessage ?? 'Kategori berhasil ditambahkan.')
          : (viewModel.errorMessage ?? 'Kategori gagal ditambahkan.'),
      isError: !success,
    );
  }

  Future<void> _editCategory(Category category) async {
    final result = await showCategoryFormDialog(
      context,
      initialType: category.type,
      category: category,
    );
    if (result == null || !mounted) {
      return;
    }

    final categoryViewModel = context.read<CategoryViewModel>();
    final transactionViewModel = context.read<TransactionViewModel>();
    final success = await categoryViewModel.updateCategory(
      id: category.id,
      name: result.name,
    );
    if (!mounted) {
      return;
    }

    if (success) {
      unawaited(transactionViewModel.refresh(showLoading: false));
    }

    showAppSnackBar(
      context,
      success
          ? (categoryViewModel.successMessage ?? 'Kategori diperbarui.')
          : (categoryViewModel.errorMessage ?? 'Kategori gagal diperbarui.'),
      isError: !success,
    );
  }

  Future<void> _deleteCategory(Category category) async {
    final confirmed = await showConfirmationDialog(
      context,
      title: 'Hapus kategori?',
      message: 'Kategori "${category.name}" akan dihapus permanen.',
    );
    if (!confirmed || !mounted) {
      return;
    }

    final categoryViewModel = context.read<CategoryViewModel>();
    final transactionViewModel = context.read<TransactionViewModel>();
    final success = await categoryViewModel.deleteCategory(category.id);
    if (!mounted) {
      return;
    }

    if (success) {
      transactionViewModel.handleCategoryDeleted(category.id);
    }

    showAppSnackBar(
      context,
      success
          ? (categoryViewModel.successMessage ?? 'Kategori dihapus.')
          : (categoryViewModel.errorMessage ?? 'Kategori gagal dihapus.'),
      isError: !success,
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.onEdit,
    required this.onDelete,
  });

  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isIncome = category.type == TransactionType.income;
    final accent = isIncome ? AppColors.income : AppColors.expense;
    final soft = isIncome ? AppColors.incomeSoft : AppColors.expenseSoft;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
          child: Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isIncome
                      ? Icons.south_west_rounded
                      : Icons.north_east_rounded,
                  color: accent,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Aksi kategori',
                icon: const Icon(
                  Icons.more_vert,
                  size: 20,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    onEdit();
                  } else if (value == 'delete') {
                    onDelete();
                  }
                },
                itemBuilder: (context) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'edit',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Ubah nama'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'delete',
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.delete_outline,
                          size: 18,
                          color: AppColors.expense,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Hapus',
                          style: TextStyle(color: AppColors.expense),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
