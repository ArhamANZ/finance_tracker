import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';

class DatabaseService {
  static const String transactionBoxName = 'transactions';
  static const String categoryBoxName = 'categories';
  static const String budgetBoxName = 'budgets';
  static const String settingsBoxName = 'settings';

  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());

    // Open boxes
    await Hive.openBox<TransactionModel>(transactionBoxName);
    await Hive.openBox<CategoryModel>(categoryBoxName);
    await Hive.openBox<BudgetModel>(budgetBoxName);
    await Hive.openBox(settingsBoxName);
  }

  // ─── Transactions ──────────────────────────────────────────

  static Box<TransactionModel> get transactionBox =>
      Hive.box<TransactionModel>(transactionBoxName);

  static Future<void> addTransaction(TransactionModel transaction) async {
    await transactionBox.put(transaction.id, transaction);
  }

  static Future<void> updateTransaction(TransactionModel transaction) async {
    await transactionBox.put(transaction.id, transaction);
  }

  static Future<void> deleteTransaction(String id) async {
    await transactionBox.delete(id);
  }

  static List<TransactionModel> getAllTransactions() {
    return transactionBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static List<TransactionModel> getTransactionsByDateRange(
      DateTime start, DateTime end) {
    return transactionBox.values
        .where((t) =>
            t.date.isAfter(start.subtract(const Duration(days: 1))) &&
            t.date.isBefore(end.add(const Duration(days: 1))))
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  static List<TransactionModel> getTransactionsForMonth(int month, int year) {
    return transactionBox.values
        .where((t) => t.date.month == month && t.date.year == year)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ─── Categories ────────────────────────────────────────────

  static Box<CategoryModel> get categoryBox =>
      Hive.box<CategoryModel>(categoryBoxName);

  static Future<void> addCategory(CategoryModel category) async {
    await categoryBox.put(category.name, category);
  }

  static List<CategoryModel> getAllCategories() {
    return categoryBox.values.toList();
  }

  static List<CategoryModel> getCategoriesByType(String type) {
    return categoryBox.values.where((c) => c.type == type).toList();
  }

  static Future<void> seedDefaultCategories() async {
    if (categoryBox.isNotEmpty) return;

    final defaults = [
      CategoryModel(
        name: 'Food & Dining',
        iconCode: Icons.restaurant.codePoint,
        colorValue: const Color(0xFFFF5252).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Transport',
        iconCode: Icons.directions_car.codePoint,
        colorValue: const Color(0xFF42A5F5).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Entertainment',
        iconCode: Icons.movie.codePoint,
        colorValue: const Color(0xFFAB47BC).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Shopping',
        iconCode: Icons.shopping_bag.codePoint,
        colorValue: const Color(0xFFFFAB40).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Bills & Utilities',
        iconCode: Icons.receipt_long.codePoint,
        colorValue: const Color(0xFF26A69A).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Healthcare',
        iconCode: Icons.local_hospital.codePoint,
        colorValue: const Color(0xFFEC407A).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Education',
        iconCode: Icons.school.codePoint,
        colorValue: const Color(0xFF5C6BC0).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Other Expense',
        iconCode: Icons.more_horiz.codePoint,
        colorValue: const Color(0xFF78909C).value,
        type: 'expense',
      ),
      CategoryModel(
        name: 'Salary',
        iconCode: Icons.account_balance.codePoint,
        colorValue: const Color(0xFF00E676).value,
        type: 'income',
      ),
      CategoryModel(
        name: 'Freelance',
        iconCode: Icons.laptop_mac.codePoint,
        colorValue: const Color(0xFF00D9FF).value,
        type: 'income',
      ),
      CategoryModel(
        name: 'Other Income',
        iconCode: Icons.attach_money.codePoint,
        colorValue: const Color(0xFF69F0AE).value,
        type: 'income',
      ),
    ];

    for (final cat in defaults) {
      await categoryBox.put(cat.name, cat);
    }
  }

  // ─── Budgets ───────────────────────────────────────────────

  static Box<BudgetModel> get budgetBox =>
      Hive.box<BudgetModel>(budgetBoxName);

  static Future<void> addBudget(BudgetModel budget) async {
    await budgetBox.put(budget.id, budget);
  }

  static Future<void> updateBudget(BudgetModel budget) async {
    await budgetBox.put(budget.id, budget);
  }

  static Future<void> deleteBudget(String id) async {
    await budgetBox.delete(id);
  }

  static List<BudgetModel> getBudgetsForMonth(int month, int year) {
    return budgetBox.values
        .where((b) => b.month == month && b.year == year)
        .toList();
  }

  // ─── Settings ──────────────────────────────────────────────

  static Box get settingsBox => Hive.box(settingsBoxName);

  static Future<void> clearAllData() async {
    await transactionBox.clear();
    await budgetBox.clear();
  }
}
