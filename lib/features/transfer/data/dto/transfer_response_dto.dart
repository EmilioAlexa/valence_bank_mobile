import 'package:valence_mobile/features/transfer/domain/models/transfer_result.dart';

class TransferResponseDto {
  const TransferResponseDto({required this.transactionId});

  final String transactionId;

  factory TransferResponseDto.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;
    return TransferResponseDto(
      transactionId: data['transactionId'] as String,
    );
  }

  TransferResult toDomain() {
    return TransferResult(transactionId: transactionId);
  }
}
