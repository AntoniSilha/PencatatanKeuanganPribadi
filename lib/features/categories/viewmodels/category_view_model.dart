import 'package:flutter/foundation.dart' hide Category;

import '../../../core/errors/app_exception.dart';
import '../../../core/models/transaction_type.dart';
import '../models/category.dart';
import '../repositories/category_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  CategoryViewModel(this._repository);

  final CategoryRepository _repository;

  List<Category> _categories = const <Category>[];
  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;
  String? _errorMessage;
  String? _successMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  bool get isEmpty => _hasLoaded && _categories.isEmpty;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  List<Category> get incomeCategories => _categories
      .where((category) => category.type == TransactionType.income)
      .toList(growable: false);

  List<Category> get expenseCategories => _categories
      .where((category) => category.type == TransactionType.expense)
      .toList(growable: false);

  Future<void> load() async {
    if (_disposed || _isLoading) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    _safeNotify();

    try {
      _categories = await _repository.getAll();
      _hasLoaded = true;
    } on AppException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Kategori gagal dimuat. Silakan coba lagi.';
    } finally {
      _isLoading = false;
      _safeNotify();
    }
  }

  Future<bool> createCategory({
    required String name,
    required TransactionType type,
  }) {
    return _runMutation(
      action: () async {
        await _repository.create(name: name, type: type);
      },
      successMessage: 'Kategori berhasil ditambahkan.',
      failureMessage: 'Kategori gagal disimpan. Silakan coba lagi.',
    );
  }

  Future<bool> updateCategory({
    required int id,
    required String name,
    TransactionType? type,
  }) {
    return _runMutation(
      action: () async {
        await _repository.update(id: id, name: name, type: type);
      },
      successMessage: 'Kategori berhasil diperbarui.',
      failureMessage: 'Kategori gagal diperbarui. Silakan coba lagi.',
    );
  }

  Future<bool> deleteCategory(int id) {
    return _runMutation(
      action: () async {
        await _repository.delete(id);
      },
      successMessage: 'Kategori berhasil dihapus.',
      failureMessage: 'Kategori gagal dihapus. Silakan coba lagi.',
    );
  }

  Future<bool> _runMutation({
    required Future<void> Function() action,
    required String successMessage,
    required String failureMessage,
  }) async {
    if (_disposed || _isSaving) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    _safeNotify();

    var success = false;
    try {
      await action();
      _successMessage = successMessage;
      success = true;
    } on AppException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = failureMessage;
    }

    if (success) {
      try {
        _categories = await _repository.getAll();
        _hasLoaded = true;
      } on AppException catch (error) {
        _errorMessage =
            'Perubahan tersimpan, tetapi daftar kategori gagal dimuat ulang. '
            '${error.message}';
      } catch (_) {
        _errorMessage =
            'Perubahan tersimpan, tetapi daftar kategori gagal dimuat ulang.';
      }
    }

    _isSaving = false;
    _safeNotify();
    return success;
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
