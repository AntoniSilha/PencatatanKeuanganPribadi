import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/models/transaction_type.dart';
import '../models/monthly_summary.dart';
import '../models/transaction.dart';
import '../repositories/transaction_repository.dart';

/// State dan aksi untuk transaksi, ringkasan bulanan, pencarian, dan filter.
class TransactionViewModel extends ChangeNotifier {
  TransactionViewModel(this._repository, {DateTime? initialMonth}) {
    final now = initialMonth ?? DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  final TransactionRepository _repository;

  late DateTime _selectedMonth;
  List<MoneyTransaction> _monthTransactions = const <MoneyTransaction>[];
  MonthlySummary _summary = MonthlySummary.zero;

  String _searchQuery = '';
  TransactionType? _typeFilter;
  int? _categoryFilterId;

  bool _isLoading = false;
  bool _isSaving = false;
  bool _hasLoaded = false;
  bool _disposed = false;
  String? _errorMessage;
  String? _successMessage;
  int _loadRequestId = 0;

  DateTime get selectedMonth => _selectedMonth;
  List<MoneyTransaction> get monthTransactions => _monthTransactions;
  MonthlySummary get summary => _summary;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get hasLoaded => _hasLoaded;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  String get searchQuery => _searchQuery;
  TransactionType? get typeFilter => _typeFilter;
  int? get categoryFilterId => _categoryFilterId;

  bool get hasActiveFilters =>
      _searchQuery.trim().isNotEmpty ||
      _typeFilter != null ||
      _categoryFilterId != null;

  List<MoneyTransaction> get visibleTransactions {
    final query = _searchQuery.trim().toLowerCase();

    return _monthTransactions
        .where((transaction) {
          if (query.isNotEmpty) {
            final description = transaction.description?.toLowerCase() ?? '';
            if (!description.contains(query)) {
              return false;
            }
          }
          if (_typeFilter != null && transaction.type != _typeFilter) {
            return false;
          }
          if (_categoryFilterId != null &&
              transaction.categoryId != _categoryFilterId) {
            return false;
          }
          return true;
        })
        .toList(growable: false);
  }

  Future<void> loadMonth(DateTime month) {
    return _loadMonth(month, showLoading: true);
  }

  Future<void> refresh({bool showLoading = true}) {
    return _loadMonth(_selectedMonth, showLoading: showLoading);
  }

  Future<void> _loadMonth(DateTime month, {required bool showLoading}) async {
    if (_disposed) {
      return;
    }

    final normalizedMonth = DateTime(month.year, month.month);
    final monthChanged =
        normalizedMonth.year != _selectedMonth.year ||
        normalizedMonth.month != _selectedMonth.month;
    _selectedMonth = normalizedMonth;
    final requestId = ++_loadRequestId;

    if (monthChanged) {
      _monthTransactions = const <MoneyTransaction>[];
      _summary = MonthlySummary.zero;
      _hasLoaded = false;
    }

    if (showLoading) {
      _isLoading = true;
    }
    _errorMessage = null;
    _safeNotify();

    try {
      final transactionsFuture = _repository.getByMonth(
        normalizedMonth.year,
        normalizedMonth.month,
      );
      final summaryFuture = _repository.getMonthlySummary(
        normalizedMonth.year,
        normalizedMonth.month,
      );

      final transactions = await transactionsFuture;
      final summary = await summaryFuture;

      if (_disposed || requestId != _loadRequestId) {
        return;
      }

      _monthTransactions = transactions;
      _summary = summary;
      _hasLoaded = true;
    } on AppException catch (error) {
      if (!_disposed && requestId == _loadRequestId) {
        _errorMessage = error.message;
      }
    } catch (_) {
      if (!_disposed && requestId == _loadRequestId) {
        _errorMessage = 'Transaksi gagal dimuat. Silakan coba lagi.';
      }
    } finally {
      if (!_disposed && requestId == _loadRequestId) {
        _isLoading = false;
        _safeNotify();
      }
    }
  }

  Future<bool> saveTransaction({
    int? id,
    required TransactionType type,
    required int categoryId,
    required int amount,
    required DateTime transactionDate,
    String? description,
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
      if (id == null) {
        await _repository.create(
          categoryId: categoryId,
          type: type,
          amount: amount,
          description: description,
          transactionDate: transactionDate,
        );
        _successMessage = 'Transaksi berhasil ditambahkan.';
      } else {
        await _repository.update(
          id: id,
          categoryId: categoryId,
          type: type,
          amount: amount,
          description: description,
          transactionDate: transactionDate,
        );
        _successMessage = 'Transaksi berhasil diperbarui.';
      }
      success = true;
    } on AppException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Transaksi gagal disimpan. Silakan coba lagi.';
    } finally {
      _isSaving = false;
      _safeNotify();
    }

    if (success) {
      await refresh(showLoading: false);
    }
    return success;
  }

  Future<bool> deleteTransaction(int id) async {
    if (_disposed || _isSaving) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    _successMessage = null;
    _safeNotify();

    var success = false;
    try {
      await _repository.delete(id);
      _successMessage = 'Transaksi berhasil dihapus.';
      success = true;
    } on AppException catch (error) {
      _errorMessage = error.message;
    } catch (_) {
      _errorMessage = 'Transaksi gagal dihapus. Silakan coba lagi.';
    } finally {
      _isSaving = false;
      _safeNotify();
    }

    if (success) {
      await refresh(showLoading: false);
    }
    return success;
  }

  void setSearchQuery(String value) {
    if (_searchQuery == value) {
      return;
    }
    _searchQuery = value;
    _safeNotify();
  }

  void setTypeFilter(TransactionType? type) {
    if (_typeFilter == type) {
      return;
    }
    _typeFilter = type;
    _safeNotify();
  }

  void setCategoryFilter(int? categoryId) {
    if (_categoryFilterId == categoryId) {
      return;
    }
    _categoryFilterId = categoryId;
    _safeNotify();
  }

  void handleCategoryDeleted(int categoryId) {
    if (_categoryFilterId != categoryId) {
      return;
    }
    _categoryFilterId = null;
    _safeNotify();
  }

  void clearFilters() {
    if (!hasActiveFilters) {
      return;
    }
    _searchQuery = '';
    _typeFilter = null;
    _categoryFilterId = null;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _loadRequestId++;
    super.dispose();
  }
}
