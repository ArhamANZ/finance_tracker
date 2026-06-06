import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_service.dart';
import '../providers/transaction_provider.dart';
import '../providers/budget_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppTheme.warningColor),
            SizedBox(width: 10),
            Text(
              'Clear All Data',
              style: TextStyle(color: AppTheme.textPrimary),
            ),
          ],
        ),
        content: const Text(
          'This will permanently delete all transactions and budgets. This action cannot be undone.',
          style: TextStyle(color: AppTheme.textSecondary, height: 1.5),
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
            onPressed: () async {
              await DatabaseService.clearAllData();
              if (context.mounted) {
                context.read<TransactionProvider>().loadTransactions();
                final now = DateTime.now();
                context.read<BudgetProvider>().loadBudgets(now.month, now.year);
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All data has been cleared.'),
                    backgroundColor: AppTheme.surface,
                  ),
                );
              }
            },
            child: const Text(
              'Clear Everything',
              style: TextStyle(color: AppTheme.expenseColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        children: [
          // ─── Data Management ─────────────────────────────────
          _buildSectionHeader('Data Management'),
          const SizedBox(height: 8),
          _buildCard(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.warning_amber_rounded,
                  color: AppTheme.expenseColor,
                ),
                title: const Text(
                  'Clear All Data',
                  style: TextStyle(color: AppTheme.textPrimary),
                ),
                subtitle: const Text(
                  'Delete all transactions and budgets',
                  style: TextStyle(color: AppTheme.textHint, fontSize: 12),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: AppTheme.textHint,
                ),
                onTap: () => _showClearDataDialog(context),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ─── About ───────────────────────────────────────────
          _buildSectionHeader('About'),
          const SizedBox(height: 8),
          _buildCard(
            children: [
              const ListTile(
                leading: Icon(
                  Icons.info_outline,
                  color: AppTheme.primary,
                ),
                title: Text(
                  'App Version',
                  style: TextStyle(color: AppTheme.textPrimary),
                ),
                trailing: Text(
                  '1.0.0',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ),
              const Divider(
                height: 1,
                indent: 56,
                color: AppTheme.divider,
              ),
              const ListTile(
                leading: Icon(
                  Icons.account_balance_wallet,
                  color: AppTheme.primary,
                ),
                title: Text(
                  'Finance Tracker',
                  style: TextStyle(color: AppTheme.textPrimary),
                ),
                subtitle: Text(
                  'Track your income, expenses, and budgets with ease.',
                  style: TextStyle(
                    color: AppTheme.textHint,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ─── Coming Soon ─────────────────────────────────────
          _buildSectionHeader('Coming Soon', greyed: true),
          const SizedBox(height: 8),
          Opacity(
            opacity: 0.45,
            child: _buildCard(
              children: [
                const ListTile(
                  enabled: false,
                  leading: Icon(
                    Icons.cloud_upload_outlined,
                    color: AppTheme.textHint,
                  ),
                  title: Text(
                    'Cloud Backup',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  subtitle: Text(
                    'Sync your data across devices',
                    style: TextStyle(color: AppTheme.textHint, fontSize: 12),
                  ),
                ),
                const Divider(
                  height: 1,
                  indent: 56,
                  color: AppTheme.divider,
                ),
                const ListTile(
                  enabled: false,
                  leading: Icon(
                    Icons.download_outlined,
                    color: AppTheme.textHint,
                  ),
                  title: Text(
                    'Export to CSV',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  subtitle: Text(
                    'Download your data as a spreadsheet',
                    style: TextStyle(color: AppTheme.textHint, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {bool greyed = false}) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: greyed ? AppTheme.textHint.withOpacity(0.5) : AppTheme.textHint,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: children,
      ),
    );
  }
}
