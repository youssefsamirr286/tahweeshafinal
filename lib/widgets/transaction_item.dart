// lib/widgets/transaction_item.dart

import 'package:flutter/material.dart';
import '../utils/app_colors.dart'; // <--- FIX: Correct path to AppColors

/// A reusable widget that displays a single transaction in a list.
/// 
/// It shows the title, category, date, and amount with color-coding 
/// for income (green) and expenses (red).
class TransactionItem extends StatelessWidget {
  /// The main label for the transaction (e.g., "Grocery Shopping").
  final String title;
  
  /// The secondary label, usually showing category and date.
  final String subtitle;
  
  /// The formatted amount string with currency symbol.
  final String amount;
  
  /// The icon representing the transaction category.
  final IconData icon;
  
  /// Whether this item represents an income or an expense.
  final bool isIncome;

  const TransactionItem({
    super.key,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
    required this.isIncome,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardDark,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          Text(amount,
              style: TextStyle(
                  color: isIncome ? AppColors.primary : AppColors.error,
                  fontWeight: FontWeight.bold,
                  fontSize: 16)),
        ],
      ),
    );
  }
}