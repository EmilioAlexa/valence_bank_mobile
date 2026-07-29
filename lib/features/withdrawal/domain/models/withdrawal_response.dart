import 'package:valence_mobile/features/withdrawal/domain/models/withdrawal_transaction_reference.dart';

class WithdrawalResponse {
  const WithdrawalResponse({
    required this.message,
    required this.data,
  });

  final String message;
  final WithdrawalTransactionReference data;

  factory WithdrawalResponse.fromJson(Map<String, dynamic> json) {
    return WithdrawalResponse(
      message: json['message'] as String,
      data: WithdrawalTransactionReference.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {'message': message, 'data': data.toJson()};
  }

  WithdrawalResponse copyWith({
    String? message,
    WithdrawalTransactionReference? data,
  }) {
    return WithdrawalResponse(
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}
