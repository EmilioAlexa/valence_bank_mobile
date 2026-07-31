enum MovementType { deposit, transfer, withdrawal, unknown }

enum TransferDirection { incoming, outgoing, none }

class Transaction {
  const Transaction({
    required this.type,
    required this.transferDirection,
    this.internalId,
    this.amount,
    this.description,
    this.createdAt,
    this.status,
  });

  final String? internalId;
  final MovementType type;
  final TransferDirection transferDirection;
  final double? amount;
  final String? description;
  final DateTime? createdAt;
  final String? status;

  Map<String, dynamic> toJson() => {
        if (internalId != null) 'id': internalId,
        'type': type.name,
        'transfer_direction': transferDirection.name,
        if (amount != null) 'amount': amount,
        if (description != null) 'description': description,
        if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
        if (status != null) 'status': status,
      };

  Transaction copyWith({
    Object? internalId = _unset,
    MovementType? type,
    TransferDirection? transferDirection,
    Object? amount = _unset,
    Object? description = _unset,
    Object? createdAt = _unset,
    Object? status = _unset,
  }) {
    return Transaction(
      internalId: identical(internalId, _unset)
          ? this.internalId
          : internalId as String?,
      type: type ?? this.type,
      transferDirection: transferDirection ?? this.transferDirection,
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
}

const _unset = Object();
