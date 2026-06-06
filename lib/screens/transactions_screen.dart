import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_provider.dart';
import '../providers/category_provider.dart';
import '../widgets/transaction_tile.dart';
import '../theme/app_theme.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _dateLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = today.difference(target).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    if (date.year == now.year) return DateFormat('MMMM d').format(date);
    return DateFormat('MMMM d, y').format(date);
  }

  /// Groups transactions by date (year-month-day) and returns an ordered list
  /// of entries with date-key → list of transactions, sorted newest first.
  List<MapEntry<DateTime, List<dynamic>>> _groupByDate(
      List<dynamic> transactions) {
    final map = <DateTime, List<dynamic>>{};
    for (final t in transactions) {
      final key = DateTime(t.date.year, t.date.month, t.date.day);
      map.putIfAbsent(key, () => []).add(t);
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    // Sort transactions within each group newest first
    for (final entry in entries) {
      entry.value.sort((a, b) => b.date.compareTo(a.date));
    }
    return entries;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Transactions'),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, txProvider, _) {
          return Consumer<CategoryProvider>(
            builder: (context, catProvider, _) {
              final transactions = txProvider.transactions;
              final grouped = _groupByDate(transactions);

              return Column(
                children: [
                  // ─── Search Bar ──────────────────────────────
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(color: AppTheme.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'Search transactions...',
                        prefixIcon: const Icon(Icons.search,
                            color: AppTheme.textHint, size: 20),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? GestureDetector(
                                onTap: () {
                                  _searchController.clear();
                                  txProvider.setSearchQuery('');
                                },
                                child: const Icon(Icons.close,
                                    color: AppTheme.textHint, size: 18),
                              )
                            : null,
                      ),
                      onChanged: (value) {
                        txProvider.setSearchQuery(value);
                        setState(() {}); // refresh suffix icon visibility
                      },
                    ),
                  ),

                  // ─── Filter Chips ───────────────────────────
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Row(
                      children: [
                        _FilterChip(
                          label: 'All',
                          selected: txProvider.filterType == 'all',
                          onTap: () => txProvider.setFilter('all'),
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Income',
                          selected: txProvider.filterType == 'income',
                          onTap: () => txProvider.setFilter('income'),
                          activeColor: AppTheme.incomeColor,
                        ),
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: 'Expense',
                          selected: txProvider.filterType == 'expense',
                          onTap: () => txProvider.setFilter('expense'),
                          activeColor: AppTheme.expenseColor,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ─── Transaction List / Empty State ─────────
                  Expanded(
                    child: transactions.isEmpty
                        ? _buildEmptyState()
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: grouped.length,
                            itemBuilder: (context, sectionIndex) {
                              final entry = grouped[sectionIndex];
                              final dateKey = entry.key;
                              final items = entry.value;

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Date header
                                  Padding(
                                    padding: EdgeInsets.only(
                                      top: sectionIndex == 0 ? 4 : 16,
                                      bottom: 8,
                                    ),
                                    child: Text(
                                      _dateLabel(dateKey),
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  // Transactions for this date
                                  ...items.map((tx) {
                                    final category =
                                        catProvider.getCategoryByName(
                                            tx.category);
                                    return TransactionTile(
                                      transaction: tx,
                                      category: category,
                                      onTap: () {},
                                      onDelete: () =>
                                          _confirmDelete(context, txProvider, tx),
                                    );
                                  }),
                                ],
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.receipt_long_rounded,
              size: 64, color: AppTheme.textHint.withOpacity(0.4)),
          const SizedBox(height: 16),
          const Text(
            'No transactions found',
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tap + to add your first transaction',
            style: TextStyle(
              color: AppTheme.textHint,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context,
      TransactionProvider provider, dynamic tx) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Transaction',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Are you sure you want to delete "${tx.title}"?',
          style: const TextStyle(color: AppTheme.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Cancel', style: TextStyle(color: AppTheme.textHint)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete',
                style: TextStyle(color: AppTheme.expenseColor)),
          ),
        ],
      ),
    );

    if (result == true) {
      await provider.deleteTransaction(tx.id);
    }
  }
}

// ─── Private Filter Chip Widget ──────────────────────────────────────────────

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color activeColor;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.activeColor = AppTheme.primary,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? activeColor.withOpacity(0.2) : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: selected
              ? Border.all(color: activeColor, width: 1)
              : Border.all(color: Colors.transparent),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeColor : AppTheme.textHint,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
