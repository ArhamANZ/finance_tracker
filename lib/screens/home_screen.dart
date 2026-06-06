import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../models/category_model.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isWeekly = false; // false = monthly, true = weekly
  final now = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return Consumer2<TransactionProvider, CategoryProvider>(
      builder: (context, txProvider, catProvider, _) {
        final month = now.month;
        final year = now.year;
        final income = txProvider.getIncomeForMonth(month, year);
        final expense = txProvider.getExpenseForMonth(month, year);
        final balance = income - expense;
        final recentTransactions = txProvider.getRecentTransactions(count: 5);

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Text(
                  'Dashboard',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('MMMM yyyy').format(now),
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),

                // Summary Cards
                Row(
                  children: [
                    SummaryCard(
                      label: 'Balance',
                      amount: '৳${_formatAmount(balance)}',
                      icon: Icons.account_balance_wallet,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 10),
                    SummaryCard(
                      label: 'Income',
                      amount: '৳${_formatAmount(income)}',
                      icon: Icons.arrow_downward,
                      color: AppTheme.incomeColor,
                    ),
                    const SizedBox(width: 10),
                    SummaryCard(
                      label: 'Expense',
                      amount: '৳${_formatAmount(expense)}',
                      icon: Icons.arrow_upward,
                      color: AppTheme.expenseColor,
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Toggle Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Spending Overview',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          _buildToggle('Weekly', _isWeekly),
                          _buildToggle('Monthly', !_isWeekly),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Bar Chart
                _buildBarChart(txProvider, month, year),
                const SizedBox(height: 24),

                // Pie Chart Section
                if (expense > 0) ...[
                  const Text(
                    'By Category',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPieChart(txProvider, catProvider, month, year),
                  const SizedBox(height: 24),
                ],

                // Recent Transactions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Transactions',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${recentTransactions.length} items',
                      style: const TextStyle(
                        color: AppTheme.textHint,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (recentTransactions.isEmpty)
                  _buildEmptyState()
                else
                  ...recentTransactions.map((tx) => TransactionTile(
                        transaction: tx,
                        category: catProvider.getCategoryByName(tx.category),
                        onDelete: () {
                          txProvider.deleteTransaction(tx.id);
                        },
                      )),
                const SizedBox(height: 80),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildToggle(String label, bool isActive) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isWeekly = label == 'Weekly';
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isActive ? AppTheme.primary.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? AppTheme.primary : AppTheme.textHint,
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildBarChart(TransactionProvider txProvider, int month, int year) {
    if (_isWeekly) {
      return _buildWeeklyBarChart(txProvider);
    } else {
      return _buildMonthlyBarChart(txProvider, month, year);
    }
  }

  Widget _buildWeeklyBarChart(TransactionProvider txProvider) {
    final endDate = DateTime(now.year, now.month, now.day);
    final startDate = endDate.subtract(const Duration(days: 6));
    final dailyExpenses = txProvider.getDailyExpenses(startDate, endDate);

    final dayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final entries = dailyExpenses.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    double maxY = 0;
    for (final e in entries) {
      if (e.value > maxY) maxY = e.value;
    }
    if (maxY == 0) maxY = 1000;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY * 1.2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppTheme.surface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '৳${NumberFormat('#,##0').format(rod.toY)}',
                  const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx >= 0 && idx < entries.length) {
                    final dayOfWeek = entries[idx].key.weekday;
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        dayLabels[dayOfWeek - 1],
                        style: const TextStyle(
                          color: AppTheme.textHint,
                          fontSize: 11,
                        ),
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: entries.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.value,
                  color: AppTheme.primary,
                  width: 20,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildMonthlyBarChart(
      TransactionProvider txProvider, int month, int year) {
    final weeklyExpenses = txProvider.getWeeklyExpensesForMonth(month, year);

    double maxY = 0;
    for (int w = 1; w <= 5; w++) {
      final val = weeklyExpenses[w] ?? 0;
      if (val > maxY) maxY = val;
    }
    if (maxY == 0) maxY = 1000;

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY * 1.2,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (_) => AppTheme.surface,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                return BarTooltipItem(
                  '৳${NumberFormat('#,##0').format(rod.toY)}',
                  const TextStyle(
                    color: AppTheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            show: true,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'W${value.toInt()}',
                      style: const TextStyle(
                        color: AppTheme.textHint,
                        fontSize: 11,
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(5, (i) {
            final week = i + 1;
            return BarChartGroupData(
              x: week,
              barRods: [
                BarChartRodData(
                  toY: weeklyExpenses[week] ?? 0,
                  color: AppTheme.primary,
                  width: 28,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _buildPieChart(TransactionProvider txProvider,
      CategoryProvider catProvider, int month, int year) {
    final expenses = txProvider.getExpensesByCategory(month, year);
    final total = expenses.values.fold(0.0, (s, v) => s + v);

    if (expenses.isEmpty) {
      return const SizedBox.shrink();
    }

    final entries = expenses.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            height: 140,
            child: PieChart(
              PieChartData(
                sections: entries.asMap().entries.map((e) {
                  final cat = catProvider.getCategoryByName(e.value.key);
                  final color = cat != null
                      ? Color(cat.colorValue)
                      : AppTheme.chartColors[
                          e.key % AppTheme.chartColors.length];
                  return PieChartSectionData(
                    value: e.value.value,
                    color: color,
                    radius: 24,
                    showTitle: false,
                  );
                }).toList(),
                sectionsSpace: 2,
                centerSpaceRadius: 40,
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: entries.take(5).map((e) {
                final cat = catProvider.getCategoryByName(e.key);
                final color = cat != null
                    ? Color(cat.colorValue)
                    : AppTheme.textHint;
                final pct = total > 0 ? (e.value / total * 100) : 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          e.key,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${pct.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long,
            size: 48,
            color: AppTheme.textHint.withOpacity(0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'No transactions yet',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap + to add your first one',
            style: TextStyle(
              color: AppTheme.textHint,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  String _formatAmount(double amount) {
    return NumberFormat('#,##0.##').format(amount.abs());
  }
}
