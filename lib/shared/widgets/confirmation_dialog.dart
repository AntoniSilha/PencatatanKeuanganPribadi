import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

Future<bool> showConfirmationDialog(
    BuildContext context, {
      required String title,
      required String message,
      String confirmLabel = 'Hapus',
      bool isDestructive = true,
    }) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 44),
              backgroundColor: isDestructive ? AppColors.expense : null,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      );
    },
  );

  return result ?? false;
}