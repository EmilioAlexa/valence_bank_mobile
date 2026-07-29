class WithdrawalRequestDto {
  const WithdrawalRequestDto({
    required this.amount,
    this.description,
  });

  final double amount;
  final String? description;

  factory WithdrawalRequestDto.fromJson(Map<String, dynamic> json) {
    return WithdrawalRequestDto(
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

  WithdrawalRequestDto copyWith({
    double? amount,
    Object? description = _unset,
  }) {
    return WithdrawalRequestDto(
      amount: amount ?? this.amount,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
    );
  }
}

const _unset = Object();
