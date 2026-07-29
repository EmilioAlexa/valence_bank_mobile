class WithdrawalTransactionReference {
  const WithdrawalTransactionReference({required this.transactionId});

  final String transactionId;

  factory WithdrawalTransactionReference.fromJson(
    Map<String, dynamic> json,
  ) {
    return WithdrawalTransactionReference(
      transactionId: json['transactionId'] as String,
    );
  }

  Map<String, dynamic> toJson() => {'transactionId': transactionId};

  WithdrawalTransactionReference copyWith({String? transactionId}) {
    return WithdrawalTransactionReference(
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
