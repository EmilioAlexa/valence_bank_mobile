import 'package:valence_mobile/features/transactions/domain/models/transaction.dart';

class TransactionDto {
  const TransactionDto({
    this.id,
    this.type,
    this.amount,
    this.description,
    this.createdAt,
    this.status,
  });

  final String? id;
  final String? type;
  final double? amount;
  final String? description;
  final DateTime? createdAt;
  final String? status;

  factory TransactionDto.fromJson(Map<String, dynamic> json) {
    return TransactionDto(
      id: _string(json['id']),
      type: _string(json['type']),
      amount: _number(json['amount']),
      description: _string(json['description']),
      createdAt: _date(json['created_at']),
      status: _string(json['status']),
    );
  }

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        if (type != null) 'type': type,
        if (amount != null) 'amount': amount,
        if (description != null) 'description': description,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (status != null) 'status': status,
      };

  TransactionDto copyWith({
    Object? id = _unset,
    Object? type = _unset,
    Object? amount = _unset,
    Object? description = _unset,
    Object? createdAt = _unset,
    Object? status = _unset,
  }) {
    return TransactionDto(
      id: identical(id, _unset) ? this.id : id as String?,
      type: identical(type, _unset) ? this.type : type as String?,
      amount: identical(amount, _unset) ? this.amount : amount as double?,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
      createdAt: identical(createdAt, _unset)
          ? this.createdAt
          : createdAt as DateTime?,
      status: identical(status, _unset) ? this.status : status as String?,
    );
  }

  Transaction toDomain() {
    return Transaction(
      internalId: id,
      type: _movementType(type),
      transferDirection: TransferDirection.none,
      amount: amount,
      description: description,
      createdAt: createdAt,
      status: status,
    );
  }

  static String? _string(Object? value) {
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
