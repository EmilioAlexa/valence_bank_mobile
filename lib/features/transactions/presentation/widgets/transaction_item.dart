import 'package:flutter/material.dart';
import 'package:valence_mobile/core/theme/theme.dart';
import 'package:valence_mobile/core/widgets/cards/app_card.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/presentation/models/transaction_view_data.dart';

class TransactionItem extends StatelessWidget {
  const TransactionItem({
    super.key,
    required this.transaction,
    this.compact = false,
  });

  final Transaction transaction;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final data = TransactionViewData.fromTransaction(transaction);
    final amountColor =
        data.isPositive == true ? AppColors.success : AppColors.textPrimary;
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primaryLighter,
              borderRadius: AppRadius.radiusM,
            ),
            child: Icon(
              data.icon,
              color: AppColors.primaryDark,
              semanticLabel: data.title,
            ),
          ),
          AppSpacing.gapM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleSmall,
                ),
                AppSpacing.gapXs,
                Text(
                  data.subtitle,
                  maxLines: compact ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodySmall,
                ),
                if (data.dateTime != null) ...[
                  AppSpacing.gapXs,
                  Text(data.dateTime!, style: AppTextStyles.labelSmall),
                ],
                if (!compact && data.detail != null) ...[
                  AppSpacing.gapXs,
                  Text(
                    data.detail!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelSmall,
                  ),
                ],
              ],
            ),
          ),
          if (data.amount != null) ...[
            AppSpacing.gapS,
            Flexible(
              child: Text(
                data.amount!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: AppTextStyles.titleSmall.copyWith(
                  color: amountColor,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
