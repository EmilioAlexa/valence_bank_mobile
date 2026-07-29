import 'package:flutter/material.dart';
import 'package:valence_mobile/core/extensions/financial_formatting.dart';
import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';

class TransactionViewData {
  const TransactionViewData({
    required this.title,
    required this.subtitle,
    required this.icon,
    this.amount,
    this.isPositive,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String? amount;
  final bool? isPositive;

  factory TransactionViewData.fromTransaction(Transaction transaction) {
    final json = transaction.toJson();
    final description = _firstString(json, const ['description']);
    final amountValue = _firstNumber(json, const ['amount']);

    return TransactionViewData(
      title: 'Movimiento',
      subtitle: description ?? 'Detalle no disponible',
      icon: Icons.receipt_long_outlined,
      amount: amountValue?.toCurrency(),
      isPositive: null,
    );
  }

  static String? _firstString(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  static num? _firstNumber(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value;
    }
    return null;
  }
}
