import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/database_service.dart';

class TransactionProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];
  String _filterType = 'all'; // 'all', 'income', 'expense'
  String _searchQuery = '';

  List<TransactionModel> get transactions {
    var list = List<TransactionModel>.from(_transactions);

    if (_filterType == 'income') {
      list = list.where((t) => t.isIncome).toList();
    } else if (_filterType == 'expense') {
      list = list.where((t) => t.isExpense).toList();
    }

    if (_searchQuery.isNotEmpty) {
      list = list
          .where((t) =>
              t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              t.category.toLowerCase().contains(_searchQuery.toLowerCase()))
          .toList();
    }

    return list;
  }

  String get filterType => _filterType;
  String get searchQuery => _searchQuery;

  void loadTransactions() {
    _transactions = DatabaseService.getAllTransactions();
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await DatabaseService.addTransaction(transaction);
    loadTransactions();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await DatabaseService.updateTransaction(transaction);
    loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await DatabaseService.deleteTransaction(id);
    loadTransactions();
  }

  void setFilter(String type) {
    _filterType = type;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ─── Computed Values ───────────────────────────────────────

  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get balance => totalIncome - totalExpense;

  double getIncomeForMonth(int month, int year) {
    return _transactions
        .where(
            (t) => t.isIncome && t.date.month == month && t.date.year == year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getExpenseForMonth(int month, int year) {
    return _transactions
        .where(
            (t) => t.isExpense && t.date.month == month && t.date.year == year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double getBalanceForMonth(int month, int year) {
    return getIncomeForMonth(month, year) - getExpenseForMonth(month, year);
  }

  /// Returns a map of { categoryName: totalAmount } for expenses in a given month
  Map<String, double> getExpensesByCategory(int month, int year) {
    final map = <String, double>{};
    for (final t in _transactions) {
      if (t.isExpense && t.date.month == month && t.date.year == year) {
        map[t.category] = (map[t.category] ?? 0) + t.amount;
      }
    }
    return map;
  }

  /// Returns daily expense totals for a given week (7 days ending on [endDate])
  Map<DateTime, double> getDailyExpenses(DateTime startDate, DateTime endDate) {
    final map = <DateTime, double>{};
    for (var d = startDate;
        !d.isAfter(endDate);
        d = d.add(const Duration(days: 1))) {
      final key = DateTime(d.year, d.month, d.day);
      map[key] = 0;
    }
    for (final t in _transactions) {
      if (t.isExpense) {
        final key = DateTime(t.date.year, t.date.month, t.date.day);
        if (map.containsKey(key)) {
          map[key] = map[key]! + t.amount;
        }
      }
    }
    return map;
  }

  /// Returns weekly expense totals for a given month
  Map<int, double> getWeeklyExpensesForMonth(int month, int year) {
    final map = <int, double>{};
    for (final t in _transactions) {
      if (t.isExpense && t.date.month == month && t.date.year == year) {
        final weekNum = ((t.date.day - 1) ~/ 7) + 1;
        map[weekNum] = (map[weekNum] ?? 0) + t.amount;
      }
    }
    return map;
  }

  double getSpentForCategory(String categoryName, int month, int year) {
    return _transactions
        .where((t) =>
            t.isExpense &&
            t.category == categoryName &&
            t.date.month == month &&
            t.date.year == year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  List<TransactionModel> getRecentTransactions({int count = 5}) {
    final sorted = List<TransactionModel>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(count).toList();
  }
}
