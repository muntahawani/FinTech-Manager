import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/budget_provider.dart';

class BudgetProgressBar extends StatelessWidget {
  const BudgetProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<BudgetProvider>(
      builder: (context, provider, child) {
        if (provider.currentLimit <= 0) {
          return const SizedBox.shrink(); // Hide if no budget set
        }

        final double percentage = provider.percentageUsed.clamp(0.0, 1.0); 
        final int displayPercentage = (provider.percentageUsed * 100).toInt();

        Color getProgressColor(double value) {
          if (value >= 1.0) {
            return const Color(0xFFEF4444); // Red
          } else if (value >= 0.8) {
            return const Color(0xFFF59E0B); // Amber
          } else {
            return const Color(0xFF10B981); // Green
          }
        }

        return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Budget Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),
              Text(
                '$displayPercentage%',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: getProgressColor(percentage),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 12,
              backgroundColor: const Color(0xFFF8FAFF),
              valueColor: AlwaysStoppedAnimation<Color>(
                getProgressColor(percentage),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "You've used $displayPercentage% of your monthly budget",
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
            ],
          ),
        );
      },
    );
  }
}
