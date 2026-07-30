enum MovementType { deposit, transfer, withdrawal, unknown }

class Transaction {
  const Transaction({
    required this.type,
    this.amount,
    this.description,
    this.createdAt,
    this.reference,
    this.status,
  });

  final MovementType type;
  final double? amount;
  final String? description;
  final DateTime? createdAt;
  final String? reference;
  final String? status;

  Map<String, dynamic> toJson() => {
        'type': type.name,
        if (amount != null) 'amount': amount,
        if (description != null) 'description': description,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (reference != null) 'reference': reference,
        if (status != null) 'status': status,
      };

  Transaction copyWith({
    MovementType? type,
    Object? amount = _unset,
    Object? description = _unset,
    Object? createdAt = _unset,
    Object? reference = _unset,
    Object? status = _unset,
  }) {
    return Transaction(
      type: type ?? this.type,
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
}

const _unset = Object();
