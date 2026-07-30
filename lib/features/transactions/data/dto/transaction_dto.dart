import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';

class TransactionDto {
  const TransactionDto({
    this.type,
    this.amount,
    this.description,
    this.createdAt,
    this.reference,
    this.status,
  });

  final String? type;
  final double? amount;
  final String? description;
  final DateTime? createdAt;
  final String? reference;
  final String? status;

  factory TransactionDto.fromJson(Map<String, dynamic> json) {
    return TransactionDto(
      type: _string(json, const ['type', 'movement_type', 'movementType']),
      amount: _number(json['amount']),
      description: _string(json, const ['description']),
      createdAt: _date(
        _value(json, const ['created_at', 'createdAt', 'timestamp', 'date']),
      ),
      reference: _string(json, const ['reference']),
      status: _string(json, const ['status']),
    );
  }

  Map<String, dynamic> toJson() => {
        if (type != null) 'type': type,
        if (amount != null) 'amount': amount,
        if (description != null) 'description': description,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (reference != null) 'reference': reference,
        if (status != null) 'status': status,
      };

  TransactionDto copyWith({
    Object? type = _unset,
    Object? amount = _unset,
    Object? description = _unset,
    Object? createdAt = _unset,
    Object? reference = _unset,
    Object? status = _unset,
  }) {
    return TransactionDto(
      type: identical(type, _unset) ? this.type : type as String?,
      amount: identical(amount, _unset) ? this.amount : amount as double?,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
      createdAt: identical(createdAt, _unset)
          ? this.createdAt
          : createdAt as DateTime?,
      reference:
          identical(reference, _unset) ? this.reference : reference as String?,
      status: identical(status, _unset) ? this.status : status as String?,
    );
  }

  Transaction toDomain() {
    return Transaction(
      type: _movementType(type),
      amount: amount,
      description: description,
      createdAt: createdAt,
      reference: reference,
      status: status,
    );
  }

  static Object? _value(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      if (json.containsKey(key)) return json[key];
    }
    return null;
  }

  static String? _string(Map<String, dynamic> json, List<String> keys) {
    final value = _value(json, keys);
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  static double? _number(Object? value) {
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static DateTime? _date(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value);
  }

  static MovementType _movementType(String? value) {
    switch (value?.trim().toLowerCase()) {
      case 'deposit':
      case 'deposito':
      case 'depósito':
        return MovementType.deposit;
      case 'transfer':
      case 'transferencia':
        return MovementType.transfer;
      case 'withdrawal':
      case 'withdraw':
      case 'retiro':
        return MovementType.withdrawal;
      default:
        return MovementType.unknown;
    }
  }
}

const _unset = Object();
