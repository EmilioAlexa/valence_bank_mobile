class TransferRequestDto {
  const TransferRequestDto({
    required this.toAccountId,
    required this.amount,
    this.description,
  });

  final String toAccountId;
  final double amount;
  final String? description;

  factory TransferRequestDto.fromJson(Map<String, dynamic> json) {
    return TransferRequestDto(
      toAccountId: json['toAccountId'] as String,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'toAccountId': toAccountId,
      'amount': amount,
      if (description != null) 'description': description,
    };
  }

  TransferRequestDto copyWith({
    String? toAccountId,
    double? amount,
    Object? description = _unset,
  }) {
    return TransferRequestDto(
      toAccountId: toAccountId ?? this.toAccountId,
      amount: amount ?? this.amount,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
    );
  }
}

const _unset = Object();
