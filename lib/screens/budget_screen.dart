import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/budget_model.dart';
import '../providers/budget_provider.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/budget_progress_card.dart';
import '../theme/app_theme.dart';
import '../utils/icon_helper.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
    _loadBudgets();
  }

  void _loadBudgets() {
    context
        .read<BudgetProvider>()
        .loadBudgets(_selectedMonth.month, _selectedMonth.year);
  }

  void _goToPreviousMonth() {
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
    _loadBudgets();
  }

  void _goToNextMonth() {
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
    _loadBudgets();
  }

  void _showDeleteConfirmation(BudgetModel budget) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Delete Budget',
          style: TextStyle(color: AppTheme.textPrimary),
        ),
        content: Text(
          'Remove the budget for "${budget.categoryName}"?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textHint),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<BudgetProvider>().deleteBudget(
                    budget.id,
                    _selectedMonth.month,
                    _selectedMonth.year,
                  );
              Navigator.of(ctx).pop();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.expenseColor),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddBudgetDialog() {
    final categoryProvider = context.read<CategoryProvider>();
    final budgetProvider = context.read<BudgetProvider>();
    final expenseCategories = categoryProvider.expenseCategories;

    // Filter out categories that already have a budget this month
    final existingNames =
        budgetProvider.budgets.map((b) => b.categoryName).toSet();
    final availableCategories =
        expenseCategories.where((c) => !existingNames.contains(c.name)).toList();

    if (availableCategories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All expense categories already have a budget set.'),
          backgroundColor: AppTheme.surface,
        ),
      );
      return;
    }

    String? selectedCategory = availableCategories.first.name;
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Add Budget',
            style: TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  dropdownColor: AppTheme.surface,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    labelStyle: TextStyle(color: AppTheme.textHint),
                  ),
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 14,
                  ),
                  items: availableCategories.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat.name,
                      child: Row(
                        children: [
                          Icon(
                            getCategoryIcon(cat.iconCode),
                            color: Color(cat.colorValue),
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Text(cat.name),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategory = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a category';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  style: const TextStyle(color: AppTheme.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Budget Limit (৳)',
                    labelStyle: TextStyle(color: AppTheme.textHint),
                    prefixText: '৳ ',
                    prefixStyle: TextStyle(color: AppTheme.primary),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter an amount';
                    }
                    final parsed = double.tryParse(value.trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid positive amount';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppTheme.textHint),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: AppTheme.background,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  final budget = BudgetModel(
                    id: const Uuid().v4(),
                    categoryName: selectedCategory!,
                    limitAmount:
                        double.parse(amountController.text.trim()),
                    month: _selectedMonth.month,
                    year: _selectedMonth.year,
                  );
                  budgetProvider.addBudget(budget);
                  Navigator.of(ctx).pop();
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Budget'),
      ),
      body: Column(
        children: [
          // ─── Month Navigation ────────────────────────────────
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _goToPreviousMonth,
                  icon: const Icon(
                    Icons.chevron_left,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(_selectedMonth),
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                IconButton(
                  onPressed: _goToNextMonth,
                  icon: const Icon(
                    Icons.chevron_right,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // ─── Budget List ─────────────────────────────────────
          Expanded(
            child: Consumer<BudgetProvider>(
              builder: (context, budgetProvider, _) {
                final budgets = budgetProvider.budgets;

                if (budgets.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 64,
                          color: AppTheme.textHint.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No budgets set',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Tap + to create a budget for this month',
                          style: TextStyle(
                            color: AppTheme.textHint,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Consumer2<TransactionProvider, CategoryProvider>(
                  builder:
                      (context, transactionProvider, categoryProvider, _) {
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      itemCount: budgets.length,
                      itemBuilder: (context, index) {
                        final budget = budgets[index];
                        final category = categoryProvider
                            .getCategoryByName(budget.categoryName);
                        final spent =
                            transactionProvider.getSpentForCategory(
                          budget.categoryName,
                          _selectedMonth.month,
                          _selectedMonth.year,
                        );

                        final icon = category != null
                            ? getCategoryIcon(category.iconCode)
                            : Icons.category;
                        final color = category != null
                            ? Color(category.colorValue)
                            : AppTheme.primary;

                        return BudgetProgressCard(
                          categoryName: budget.categoryName,
                          icon: icon,
                          color: color,
                          spent: spent,
                          limit: budget.limitAmount,
                          onDelete: () =>
                              _showDeleteConfirmation(budget),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddBudgetDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}
