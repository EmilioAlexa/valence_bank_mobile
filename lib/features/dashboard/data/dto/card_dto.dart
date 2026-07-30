import 'package:valence_mobile/core/exceptions/api_exception.dart';
import 'package:valence_mobile/features/dashboard/domain/models/bank_card.dart';

class CardDto {
  const CardDto({
    required this.cardNumber,
    this.expiryDate,
  });

  final String cardNumber;
  final String? expiryDate;

  factory CardDto.fromJson(Map<String, dynamic> json) {
    final cardNumber = json['card_number'];
    if (cardNumber is! String || cardNumber.trim().isEmpty) {
      throw const ApiException(
        message: 'The server returned an invalid card response.',
      );
    }
    final expiry = json['expiry_date'];
    if (expiry != null && expiry is! String) {
      throw const ApiException(
        message: 'The server returned an invalid card response.',
      );
    }
    return CardDto(
      cardNumber: cardNumber,
      expiryDate:
          expiry is String && expiry.trim().isNotEmpty ? expiry.trim() : null,
    );
  }

  static CardDto? fromResponse(Object? response) {
    final value = switch (response) {
      Map<String, dynamic>() when response.containsKey('data') =>
        response['data'],
      _ => response,
    };
    if (value is List<dynamic>) {
      if (value.isEmpty) return null;
      if (value.length != 1 || value.first is! Map<String, dynamic>) {
        throw const ApiException(
          message: 'The server returned an invalid card response.',
        );
      }
      return CardDto.fromJson(value.first as Map<String, dynamic>);
    }
    if (value is Map<String, dynamic>) return CardDto.fromJson(value);
    if (value == null) return null;
    throw const ApiException(
      message: 'The server returned an invalid card response.',
    );
  }

  Map<String, dynamic> toJson() => {
        'card_number': cardNumber,
        if (expiryDate != null) 'expiry_date': expiryDate,
      };

  CardDto copyWith({
    String? cardNumber,
    Object? expiryDate = _unset,
  }) {
    return CardDto(
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: identical(expiryDate, _unset)
          ? this.expiryDate
          : expiryDate as String?,
    );
  }

  BankCard toDomain() {
    return BankCard(cardNumber: cardNumber, expiryDate: expiryDate);
  }
}

const _unset = Object();
