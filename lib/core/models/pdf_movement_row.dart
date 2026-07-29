class PdfMovementRow {
  const PdfMovementRow({
    this.amount,
    this.description,
  });

  final double? amount;
  final String? description;

  factory PdfMovementRow.fromJson(Map<String, dynamic> json) {
    return PdfMovementRow(
      amount: (json['amount'] as num?)?.toDouble(),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
    };
  }

  PdfMovementRow copyWith({
    Object? amount = _unset,
    Object? description = _unset,
  }) {
    return PdfMovementRow(
      amount: identical(amount, _unset) ? this.amount : amount as double?,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
    );
  }
}

const _unset = Object();
