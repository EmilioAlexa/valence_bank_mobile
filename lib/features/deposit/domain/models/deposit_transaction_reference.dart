class DepositTransactionReference {
  const DepositTransactionReference({required this.transactionId});

  final String transactionId;

  factory DepositTransactionReference.fromJson(Map<String, dynamic> json) {
    return DepositTransactionReference(
      transactionId: json['transactionId'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'transactionId': transactionId};

  DepositTransactionReference copyWith({String? transactionId}) {
    return DepositTransactionReference(
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
