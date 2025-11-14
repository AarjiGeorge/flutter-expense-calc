import 'package:flutter/foundation.dart';
import '../models/transaction_model.dart';
import '../models/budget_model.dart';
import '../models/category_model.dart';
import '../services/database_helper.dart';
import '../services/sms_service.dart';

class TransactionProvider with ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final SmsService _smsService = SmsService();

  List<TransactionModel> _transactions = [];
  List<BudgetModel> _budgets = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<TransactionModel> get transactions => _transactions;
  List<BudgetModel> get budgets => _budgets;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Initialize and load data
  Future<void> initialize() async {
    await loadCategories();
    await loadTransactions();
    await loadBudgets();
  }

  // Transaction operations
  Future<void> loadTransactions() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _transactions = await _db.getAllTransactions();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load transactions: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    try {
      await _db.insertTransaction(transaction);
      await loadTransactions();
    } catch (e) {
      _error = 'Failed to add transaction: $e';
      notifyListeners();
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await _db.updateTransaction(transaction);
      await loadTransactions();
    } catch (e) {
      _error = 'Failed to update transaction: $e';
      notifyListeners();
    }
  }

  Future<void> deleteTransaction(int id) async {
    try {
      await _db.deleteTransaction(id);
      await loadTransactions();
    } catch (e) {
      _error = 'Failed to delete transaction: $e';
      notifyListeners();
    }
  }

  // SMS operations
  Future<bool> requestSmsPermissions() async {
    return await _smsService.requestPermissions();
  }

  Future<void> syncTransactionsFromSMS({int daysBack = 90}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final hasPermission = await _smsService.hasPermissions();
      if (!hasPermission) {
        final granted = await _smsService.requestPermissions();
        if (!granted) {
          _error = 'SMS permission denied';
          _isLoading = false;
          notifyListeners();
          return;
        }
      }

      final smsTransactions =
          await _smsService.readTransactionMessages(daysBack: daysBack);

      // Insert new transactions
      for (var transaction in smsTransactions) {
        await _db.insertTransaction(transaction);
      }

      await loadTransactions();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to sync SMS: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  // Category operations
  Future<void> loadCategories() async {
    try {
      _categories = await _db.getAllCategories();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load categories: $e';
      notifyListeners();
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    try {
      await _db.insertCategory(category);
      await loadCategories();
    } catch (e) {
      _error = 'Failed to add category: $e';
      notifyListeners();
    }
  }

  // Budget operations
  Future<void> loadBudgets() async {
    try {
      _budgets = await _db.getAllBudgets();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load budgets: $e';
      notifyListeners();
    }
  }

  Future<void> addBudget(BudgetModel budget) async {
    try {
      await _db.insertBudget(budget);
      await loadBudgets();
    } catch (e) {
      _error = 'Failed to add budget: $e';
      notifyListeners();
    }
  }

  Future<void> updateBudget(BudgetModel budget) async {
    try {
      await _db.updateBudget(budget);
      await loadBudgets();
    } catch (e) {
      _error = 'Failed to update budget: $e';
      notifyListeners();
    }
  }

  Future<void> deleteBudget(int id) async {
    try {
      await _db.deleteBudget(id);
      await loadBudgets();
    } catch (e) {
      _error = 'Failed to delete budget: $e';
      notifyListeners();
    }
  }

  // Analytics
  Future<double> getTotalSpending(DateTime start, DateTime end) async {
    return await _db.getTotalSpending(start, end);
  }

  Future<double> getTotalIncome(DateTime start, DateTime end) async {
    return await _db.getTotalIncome(start, end);
  }

  Future<Map<String, double>> getSpendingByCategory(
      DateTime start, DateTime end) async {
    return await _db.getSpendingByCategory(start, end);
  }

  List<TransactionModel> getTransactionsByType(String type) {
    return _transactions.where((t) => t.type == type).toList();
  }

  List<TransactionModel> getTransactionsByCategory(String category) {
    return _transactions.where((t) => t.category == category).toList();
  }

  double getTotalByType(String type) {
    return _transactions
        .where((t) => t.type == type)
        .fold(0.0, (sum, t) => sum + t.amount);
  }
}
