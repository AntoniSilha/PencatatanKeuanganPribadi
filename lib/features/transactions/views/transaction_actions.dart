import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/confirmation_dialog.dart';
import '../models/transaction.dart';
import '../viewmodels/transaction_view_model.dart';

Future<void> confirmAndDeleteTransaction(
  BuildContext context,
  MoneyTransaction transaction,
) async {
  final viewModel = context.read<TransactionViewModel>();
  final description = transaction.description?.trim();
  final detail = description == null || description.isEmpty
      ? transaction.categoryName
      : '${transaction.categoryName} — $description';

  final confirmed = await showConfirmationDialog(
    context,
    title: 'Hapus transaksi?',
    message: 'Transaksi "$detail" akan dihapus permanen.',
  );

  if (!confirmed || !context.mounted) {
    return;
  }

  final success = await viewModel.deleteTransaction(transaction.id);
  if (!context.mounted) {
    return;
  }

  showAppSnackBar(
    context,
    success
        ? (viewModel.successMessage ?? 'Transaksi berhasil dihapus.')
        : (viewModel.errorMessage ?? 'Transaksi gagal dihapus.'),
    isError: !success,
  );
}
