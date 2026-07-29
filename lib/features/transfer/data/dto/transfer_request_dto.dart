class TransferRequestDto {
  const TransferRequestDto({
    required this.toAccountId,
    required this.amount,
    this.description,
  });

  final String toAccountId;
  final double amount;
  final String? description;

  Map<String, dynamic> toJson() {
    return {
      'toAccountId': toAccountId,
      'amount': amount,
      if (description != null) 'description': description,
    };
  }
}
