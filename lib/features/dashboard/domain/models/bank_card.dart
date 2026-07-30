class BankCard {
  const BankCard({
    required this.cardNumber,
    this.expiryDate,
  });

  final String cardNumber;
  final String? expiryDate;

  factory BankCard.fromJson(Map<String, dynamic> json) {
    return BankCard(
      cardNumber: json['card_number'] as String,
      expiryDate: json['expiry_date'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'card_number': cardNumber,
      'expiry_date': expiryDate,
    };
  }

  BankCard copyWith({
    String? cardNumber,
    Object? expiryDate = _unset,
  }) {
    return BankCard(
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: identical(expiryDate, _unset)
          ? this.expiryDate
          : expiryDate as String?,
    );
  }
}

const _unset = Object();
