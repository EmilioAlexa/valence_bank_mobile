import 'package:flutter/material.dart';
import 'package:valence_mobile/core/extensions/date_time_formatting.dart';
import 'package:valence_mobile/core/extensions/financial_formatting.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';
import 'package:valence_mobile/features/transactions/domain/services/movement_classifier.dart';

class TransactionViewData {
  const TransactionViewData({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.amount,
    this.dateTime,
    this.detail,
    this.isPositive,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? amount;
  final String? dateTime;
  final String? detail;
  final bool? isPositive;

  factory TransactionViewData.fromTransaction(Transaction transaction) {
    final classification = switch (transaction.type) {
      MovementType.deposit => (
          title: MovementClassifier.label(transaction),
          icon: Icons.south_west_rounded,
          isPositive: true,
        ),
      MovementType.transfer => (
          title: MovementClassifier.label(transaction),
          icon: Icons.swap_horiz_rounded,
          isPositive: null,
        ),
      MovementType.withdrawal => (
          title: MovementClassifier.label(transaction),
          icon: Icons.north_east_rounded,
          isPositive: false,
        ),
      MovementType.unknown => (
          title: MovementClassifier.label(transaction),
          icon: Icons.receipt_long_outlined,
          isPositive: null,
        ),
    };
    final detailParts = [if (transaction.status != null) transaction.status!];
    return TransactionViewData(
      title: classification.title,
      subtitle: transaction.description ?? 'No description available',
      icon: classification.icon,
      amount: transaction.amount?.toCurrency(),
      dateTime: transaction.createdAt?.toLocalDateTimeLabel(),
      detail: detailParts.isEmpty ? null : detailParts.join(' · '),
      isPositive: classification.isPositive,
    );
  }
}
