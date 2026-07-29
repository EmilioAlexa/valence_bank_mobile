class BankCard {
  const BankCard({
    required this.cvv,
    required this.cardNumber,
    required this.expiryDate,
  });

  final String cvv;
  final String cardNumber;
  final String expiryDate;

  factory BankCard.fromJson(Map<String, dynamic> json) {
    return BankCard(
      cvv: json['cvv'] as String,
      cardNumber: json['card_number'] as String,
      expiryDate: json['expiry_date'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cvv': cvv,
      'card_number': cardNumber,
      'expiry_date': expiryDate,
    };
  }

  BankCard copyWith({
    String? cvv,
    String? cardNumber,
    String? expiryDate,
  }) {
    return BankCard(
      cvv: cvv ?? this.cvv,
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}
