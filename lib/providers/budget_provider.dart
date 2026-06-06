import 'package:flutter/material.dart';
import '../models/budget_model.dart';
import '../services/database_service.dart';

class BudgetProvider extends ChangeNotifier {
  List<BudgetModel> _budgets = [];

  List<BudgetModel> get budgets => _budgets;

  void loadBudgets(int month, int year) {
    _budgets = DatabaseService.getBudgetsForMonth(month, year);
    notifyListeners();
  }

  Future<void> addBudget(BudgetModel budget) async {
    await DatabaseService.addBudget(budget);
    loadBudgets(budget.month, budget.year);
  }

  Future<void> updateBudget(BudgetModel budget) async {
    await DatabaseService.updateBudget(budget);
    loadBudgets(budget.month, budget.year);
  }

  Future<void> deleteBudget(String id, int month, int year) async {
    await DatabaseService.deleteBudget(id);
    loadBudgets(month, year);
  }

  BudgetModel? getBudgetForCategory(String categoryName) {
    try {
      return _budgets.firstWhere((b) => b.categoryName == categoryName);
    } catch (_) {
      return null;
    }
  }
}
