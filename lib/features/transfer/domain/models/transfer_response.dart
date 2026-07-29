import 'package:valence_mobile/features/transfer/domain/models/transaction_reference.dart';

class TransferResponse {
  const TransferResponse({
    required this.message,
    required this.data,
  });

  final String message;
  final TransactionReference data;

  factory TransferResponse.fromJson(Map<String, dynamic> json) {
    return TransferResponse(
      message: json['message'] as String,
      data: TransactionReference.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'data': data.toJson(),
    };
  }

  TransferResponse copyWith({
    String? message,
    TransactionReference? data,
  }) {
    return TransferResponse(
      message: message ?? this.message,
      data: data ?? this.data,
    );
  }
}
