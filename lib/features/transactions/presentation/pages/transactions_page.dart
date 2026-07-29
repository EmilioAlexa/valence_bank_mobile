import 'package:flutter/material.dart';
import 'package:valence_mobile/core/constants/theme/theme.dart';
import 'package:valence_mobile/core/utils/responsive.dart';
import 'package:valence_mobile/core/widgets/widgets.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  static const routeName = '/transactions';

  @override
  Widget build(BuildContext context) {
    return ResponsivePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ValenceAppBar(title: 'Transactions', showBackButton: false),
          AppSpacing.gapM,
          Text('Activity', style: AppTextStyles.headlineMedium),
          const SizedBox(height: 6),
          Text(
            'A clear view of every account movement.',
            style: AppTextStyles.bodyMedium,
          ),
          AppSpacing.gapL,
          const AppCard(
            child: Row(
              children: [
                Icon(Icons.receipt_long_outlined, color: AppColors.primary),
                SizedBox(width: AppSpacing.m),
                Expanded(
                  child: Text(
                    'No transaction data has been loaded.',
                    style: AppTextStyles.bodyMedium,
                  ),
                ),
              ],
            ),
          ),
          AppSpacing.gapXl,
        ],
      ),
    );
  }
}
