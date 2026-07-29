import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';

class BankCardDto {
  const BankCardDto({
    required this.cvv,
    required this.cardNumber,
    required this.expiryDate,
  });

  final String cvv;
  final String cardNumber;
  final String expiryDate;

  factory BankCardDto.fromJson(Map<String, dynamic> json) {
    return BankCardDto(
      cvv: json['cvv'] as String,
      cardNumber: json['card_number'] as String,
      expiryDate: json['expiry_date'] as String,
    );
  }

  BankCard toDomain() {
    return BankCard(
      cvv: cvv,
      cardNumber: cardNumber,
      expiryDate: expiryDate,
    );
  }
}
