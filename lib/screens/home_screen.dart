// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubits/budget_cubit.dart';
import '../cubits/settings_cubit.dart';
import '../utils/app_colors.dart';
import '../utils/app_localizations.dart';
import '../widgets/transaction_item.dart';
import 'settings_screen.dart';
import 'add_entry_screen.dart';

import 'customize_strategy_screen.dart';

/// The main dashboard screen of the application.
/// 
/// This screen displays the user's current balance, budget tracking progress,
/// and a list of recent transactions. It serves as the primary navigation hub.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access localizations and cubit states.
    final loc = AppLocalizations.of(context)!;
    final budgetCubit = context.watch<BudgetCubit>();
    final settingsCubit = context.watch<SettingsCubit>();
    
    // Retrieve current balance and determine currency symbol.
    final balance = budgetCubit.currentBalance;
    final currencySymbol = settingsCubit.state.currency == 'USD' ? r'$' : 'EGP ';

    // Format the balance for a clean display (e.g., 10K instead of 10000).
    final formattedBalance = NumberFormat.compact().format(balance);

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('app_title')),
        automaticallyImplyLeading: false, // Prevents a back button after login.
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section 1: Balance Card
            // Displays the large total balance at the top.
            _buildBalanceCard(context, '$currencySymbol$formattedBalance', loc),
            const SizedBox(height: 20),

            // Section 2: Budget Tracking
            // Shows progress bars for Essential and Lifestyle spending limits.
            _buildBudgetTracking(context, budgetCubit, loc, currencySymbol),
            const SizedBox(height: 20),

            // Section 3: Strategy Widget
            // Shows the current 50/30/20 rule and allows jumping to customization.
            _buildStrategyReminder(context, budgetCubit, loc),

            const SizedBox(height: 30),

            // Section 4: Transaction History
            Text(
              loc.translate('analytics'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),

            // Displays a placeholder if no transactions exist, otherwise lists them.
            budgetCubit.state.transactions.isEmpty
                ? Center(
                    child: Padding(
                    padding: const EdgeInsets.only(top: 20.0),
                    child: Text(loc.translate('no_transactions')),
                  ))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(), // Scroll is handled by the parent SingleChildScrollView.
                    itemCount: budgetCubit.state.transactions.length,
                    itemBuilder: (context, index) {
                      final tx = budgetCubit.state.transactions[index];
                      final formattedDate = DateFormat('MMM dd, yyyy').format(tx.date);
                      
                      // Allows deleting a transaction by swiping it to the left.
                      return Dismissible(
                        key: Key(tx.id ?? tx.hashCode.toString()),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (direction) {
                          budgetCubit.removeTransaction(tx.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${tx.title} deleted'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: TransactionItem(
                            title: tx.title,
                            subtitle: '${tx.category} • $formattedDate',
                            amount: '${tx.isIncome ? '' : '-'} $currencySymbol${tx.amount.toStringAsFixed(2)}',
                            icon: _getCategoryIcon(tx.category, tx.isIncome),
                            isIncome: tx.isIncome,
                          ),
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 80), // Padding to prevent FAB from overlapping list items.
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddEntryScreen()));
        },
        backgroundColor: AppColors.primary,
        elevation: 4,
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Builds the top card showing the total balance with a gradient background.
  Widget _buildBalanceCard(BuildContext context, String balance, AppLocalizations loc) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, Color(0xFF3B9B3E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.translate('total_balance'),
            style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 10),
          Text(
            balance,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Your money is working for you!',
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }

  /// Helper to map transaction categories to meaningful material icons.
  IconData _getCategoryIcon(String category, bool isIncome) {
    if (isIncome) {
      if (category == 'salary') return Icons.payments;
      return Icons.attach_money;
    }

    switch (category) {
      case 'food': return Icons.restaurant;
      case 'transport': return Icons.directions_car;
      case 'bills': return Icons.receipt;
      case 'entertainment': return Icons.sports_esports;
      case 'shopping': return Icons.shopping_bag;
      case 'gift': return Icons.card_giftcard;
      default: return Icons.category;
    }
  }

  /// Builds a row of progress cards for different budget categories (Essential/Lifestyle).
  Widget _buildBudgetTracking(BuildContext context, BudgetCubit cubit, AppLocalizations loc, String symbol) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          loc.translate('budget'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildBudgetCard(
              loc.translate('essential'),
              cubit.remainingEssentials,
              cubit.spentEssentials / (cubit.essentialLimit != 0 ? cubit.essentialLimit : 1),
              AppColors.primary,
              symbol,
              loc,
            ),
            const SizedBox(width: 12),
            _buildBudgetCard(
              loc.translate('lifestyle'),
              cubit.remainingLifestyle,
              cubit.spentLifestyle / (cubit.lifestyleLimit != 0 ? cubit.lifestyleLimit : 1),
              const Color(0xFF64B5F6), 
              symbol,
              loc,
            ),
          ],
        ),
      ],
    );
  }

  /// Builds an individual progress card for a specific budget bucket.
  Widget _buildBudgetCard(String title, double remaining, double progress, Color color, String symbol, AppLocalizations loc) {
    final isOver = remaining < 0; // Highlight in red if over budget.
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            const SizedBox(height: 8),
            Text(
              '$symbol${remaining.toStringAsFixed(0)}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isOver ? AppColors.error : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(loc.translate('remaining'), style: const TextStyle(color: Colors.white54, fontSize: 10)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.clamp(0.0, 1.0),
                backgroundColor: color.withOpacity(0.1),
                valueColor: AlwaysStoppedAnimation<Color>(isOver ? AppColors.error : color),
                minHeight: 6,
              ),
            ),
          ],
        ),
      ),
    );
  }


  /// Builds the interactive widget that shows the current budget strategy (e.g., 50/30/20).
  Widget _buildStrategyReminder(BuildContext context, BudgetCubit cubit, AppLocalizations loc) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const CustomizeStrategyScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardDark,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.pie_chart, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Budget Strategy',
                    style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${cubit.state.essentials.toStringAsFixed(0)}/${cubit.state.lifestyle.toStringAsFixed(0)}/${cubit.state.savings.toStringAsFixed(0)} Rule',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textSecondary),
          ],
        ),
      ),
    );
  }
}