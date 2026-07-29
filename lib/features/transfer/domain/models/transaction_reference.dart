class TransactionReference {
  const TransactionReference({required this.transactionId});

  final String transactionId;

  factory TransactionReference.fromJson(Map<String, dynamic> json) {
    return TransactionReference(
      transactionId: json['transactionId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'transactionId': transactionId};
  }

  TransactionReference copyWith({String? transactionId}) {
    return TransactionReference(
      transactionId: transactionId ?? this.transactionId,
    );
  }
}
