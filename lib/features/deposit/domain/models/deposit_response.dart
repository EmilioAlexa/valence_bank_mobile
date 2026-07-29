import 'package:valence_mobile/features/deposit/domain/models/deposit_transaction_reference.dart';

class DepositResponse {
  const DepositResponse({
    required this.message,
    required this.data,
  });

  final String message;
  final DepositTransactionReference data;

  factory DepositResponse.fromJson(Map<String, dynamic> json) {
    return DepositResponse(
      message: json['message'] as String,
      data: DepositTransactionReference.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'message': message, 'data': data.toJson()};
  }

  DepositResponse copyWith({
    String? message,
    DepositTransactionReference? data,
  }) {
    return DepositResponse(
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}
