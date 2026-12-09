import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/models/transaction_type.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/error_state.dart';
import '../../categories/viewmodels/category_view_model.dart';
import '../../categories/views/category_page.dart';
import '../models/transaction.dart';
import '../validators/transaction_validator.dart';
import '../viewmodels/transaction_view_model.dart';

class TransactionFormPage extends StatefulWidget {
  const TransactionFormPage({super.key, this.transaction});

  final MoneyTransaction? transaction;

  @override
  State<TransactionFormPage> createState() => _TransactionFormPageState();
}

class _TransactionFormPageState extends State<TransactionFormPage> {
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late TransactionType _type;
  late DateTime _transactionDate;
  int? _categoryId;
  String? _amountError;
  String? _categoryError;
  String? _submitError;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final transaction = widget.transaction;
    _type = transaction?.type ?? TransactionType.expense;
    _categoryId = transaction?.categoryId;
    _amountController = TextEditingController(
      text: transaction?.amount.toString() ?? '',
    );
    _descriptionController = TextEditingController(
      text: transaction?.description ?? '',
    );
    _transactionDate = transaction == null
        ? DateFormatter.dateOnly(DateTime.now())
        : DateFormatter.dateOnly(transaction.transactionDate);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactionViewModel = context.watch<TransactionViewModel>();
    final categoryViewModel = context.watch<CategoryViewModel>();
    final categories = categoryViewModel.categories
        .where((category) => category.type == _type)
        .toList(growable: false);
    final hasSelectedCategory = categories.any(
      (category) => category.id == _categoryId,
    );
    final isBusy = transactionViewModel.isSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah Transaksi' : 'Tambah Transaksi'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: <Widget>[
            if (categoryViewModel.isLoading)
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: LinearProgressIndicator(minHeight: 3),
              ),
            if (categoryViewModel.errorMessage != null &&
                categoryViewModel.categories.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: InlineErrorBanner(
                  message: categoryViewModel.errorMessage!,
                  onRetry: categoryViewModel.load,
                ),
              ),
            _FieldLabel(label: 'Jenis transaksi'),
            const SizedBox(height: 8),
            SegmentedButton<TransactionType>(
              segments: TransactionType.values
                  .map((type) {
                    final isIncome = type == TransactionType.income;
                    return ButtonSegment<TransactionType>(
                      value: type,
                      label: Text(type.label),
                      icon: Icon(
                        isIncome
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded,
                      ),
                    );
                  })
                  .toList(growable: false),
              selected: <TransactionType>{_type},
              showSelectedIcon: false,
              onSelectionChanged: isBusy
                  ? null
                  : (selection) {
                      final selected = selection.first;
                      if (selected == _type) {
                        return;
                      }
                      setState(() {
                        _type = selected;
                        _categoryId = null;
                        _categoryError = null;
                        _submitError = null;
                      });
                    },
            ),
            const SizedBox(height: 20),
            _FieldLabel(label: 'Kategori'),
            const SizedBox(height: 8),
            InputDecorator(
              decoration: InputDecoration(
                errorText: _categoryError,
                prefixIcon: const Icon(Icons.category_outlined),
                helperText: categories.isEmpty
                    ? 'Belum ada kategori untuk jenis ini.'
                    : null,
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: hasSelectedCategory ? _categoryId : null,
                  isExpanded: true,
                  hint: Text(
                    categories.isEmpty
                        ? 'Tambahkan kategori terlebih dahulu'
                        : 'Pilih kategori',
                  ),
                  items: categories
                      .map(
                        (category) => DropdownMenuItem<int>(
                          value: category.id,
                          child: Text(
                            category.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: isBusy || categories.isEmpty
                      ? null
                      : (value) {
                          setState(() {
                            _categoryId = value;
                            _categoryError = null;
                            _submitError = null;
                          });
                        },
                ),
              ),
            ),
            if (categories.isEmpty && !categoryViewModel.isLoading)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.of(context).push<void>(
                      MaterialPageRoute<void>(
                        builder: (_) => const CategoryPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Kelola kategori'),
                ),
              ),
            const SizedBox(height: 20),
            _FieldLabel(label: 'Nominal'),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              enabled: !isBusy,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              decoration: InputDecoration(
                hintText: 'Contoh: 250000',
                prefixText: 'Rp ',
                errorText: _amountError,
                helperText: 'Nominal harus lebih besar dari 0.',
              ),
              onChanged: (_) {
                if (_amountError != null || _submitError != null) {
                  setState(() {
                    _amountError = null;
                    _submitError = null;
                  });
                }
              },
            ),
            const SizedBox(height: 20),
            _FieldLabel(label: 'Tanggal'),
            const SizedBox(height: 8),
            InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: isBusy ? null : _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.event_outlined),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        DateFormatter.formatFull(_transactionDate),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.expand_more,
                      color: AppColors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _FieldLabel(label: 'Keterangan (opsional)'),
            const SizedBox(height: 8),
            TextField(
              controller: _descriptionController,
              enabled: !isBusy,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Contoh: Makan siang bersama teman',
                alignLabelWithHint: true,
              ),
            ),
            if (_submitError != null) ...<Widget>[
              const SizedBox(height: 16),
              InlineErrorBanner(message: _submitError!),
            ],
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: isBusy || categoryViewModel.isLoading ? null : _save,
              icon: isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(isBusy ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
      locale: const Locale('id', 'ID'),
      helpText: 'Pilih tanggal transaksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      setState(() {
        _transactionDate = DateFormatter.dateOnly(picked);
        _submitError = null;
      });
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    final amountError = TransactionValidator.validateAmount(
      _amountController.text,
    );
    final categoryError = TransactionValidator.validateCategoryId(_categoryId);

    setState(() {
      _amountError = amountError;
      _categoryError = categoryError;
      _submitError = null;
    });

    if (amountError != null || categoryError != null) {
      return;
    }

    final amount = TransactionValidator.parseAmount(_amountController.text);
    if (amount == null || _categoryId == null) {
      return;
    }

    final viewModel = context.read<TransactionViewModel>();
    final success = await viewModel.saveTransaction(
      id: widget.transaction?.id,
      type: _type,
      categoryId: _categoryId!,
      amount: amount,
      transactionDate: _transactionDate,
      description: _descriptionController.text,
    );

    if (!mounted) {
      return;
    }

    if (success) {
      showAppSnackBar(
        context,
        viewModel.successMessage ?? 'Transaksi berhasil disimpan.',
      );
      Navigator.of(context).pop(true);
      return;
    }

    setState(() {
      _submitError = viewModel.errorMessage ?? 'Transaksi gagal disimpan.';
    });
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
