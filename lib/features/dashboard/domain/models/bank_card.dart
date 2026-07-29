class BankCard {
  const BankCard({
    required this.cvv,
    required this.cardNumber,
    required this.expiryDate,
  });

  final String cvv;
  final String cardNumber;
  final String expiryDate;
}
