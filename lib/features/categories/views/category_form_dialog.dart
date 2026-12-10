import 'package:flutter/material.dart';

import '../../../core/models/transaction_type.dart';
import '../../../core/theme/app_theme.dart';
import '../models/category.dart';
import '../validators/category_validator.dart';

class CategoryFormData {
  const CategoryFormData({required this.name, required this.type});

  final String name;
  final TransactionType type;
}

Future<CategoryFormData?> showCategoryFormDialog(
  BuildContext context, {
  required TransactionType initialType,
  Category? category,
}) {
  return showDialog<CategoryFormData>(
    context: context,
    builder: (dialogContext) {
      return CategoryFormDialog(initialType: initialType, category: category);
    },
  );
}

class CategoryFormDialog extends StatefulWidget {
  const CategoryFormDialog({
    super.key,
    required this.initialType,
    this.category,
  });

  final TransactionType initialType;
  final Category? category;

  @override
  State<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<CategoryFormDialog> {
  late final TextEditingController _nameController;
  late TransactionType _type;
  String? _nameError;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _type = widget.category?.type ?? widget.initialType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'Ubah Kategori' : 'Tambah Kategori'),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: _nameController,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Nama kategori',
                  hintText: 'Contoh: Makanan',
                  errorText: _nameError,
                ),
                onChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  }
                },
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              Text(
                'Jenis kategori',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (_isEditing)
                InputDecorator(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          _type.label,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      const Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ],
                  ),
                )
              else
                SegmentedButton<TransactionType>(
                  segments: TransactionType.values
                      .map((type) {
                        return ButtonSegment<TransactionType>(
                          value: type,
                          label: Text(type.label),
                        );
                      })
                      .toList(growable: false),
                  selected: <TransactionType>{_type},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) {
                    setState(() {
                      _type = selection.first;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }

  void _submit() {
    final error = CategoryValidator.validateName(_nameController.text);
    if (error != null) {
      setState(() => _nameError = error);
      return;
    }

    Navigator.of(context)
        .pop(CategoryFormData(name: _nameController.text.trim(), type: _type));
  }
}
