class DepositRequestDto {
  const DepositRequestDto({
    required this.amount,
    this.description,
  });

  final double amount;
  final String? description;

  factory DepositRequestDto.fromJson(Map<String, dynamic> json) {
    return DepositRequestDto(
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      if (description != null) 'description': description,
    };
  }

  DepositRequestDto copyWith({
    double? amount,
    Object? description = _unset,
  }) {
    return DepositRequestDto(
      amount: amount ?? this.amount,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
    );
  }
}

const _unset = Object();
