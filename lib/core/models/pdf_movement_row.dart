class PdfMovementRow {
  const PdfMovementRow({
    required this.title,
    this.amount,
    this.description,
    this.occurredAt,
    this.status,
  });

  final String title;
  final double? amount;
  final String? description;
  final DateTime? occurredAt;
  final String? status;

  Map<String, dynamic> toJson() => {
        'title': title,
        if (amount != null) 'amount': amount,
        if (description != null) 'description': description,
        if (occurredAt != null) 'occurred_at': occurredAt!.toIso8601String(),
        if (status != null) 'status': status,
      };

  PdfMovementRow copyWith({
    String? title,
    Object? amount = _unset,
    Object? description = _unset,
    Object? occurredAt = _unset,
    Object? status = _unset,
  }) {
    return PdfMovementRow(
      title: title ?? this.title,
      amount: identical(amount, _unset) ? this.amount : amount as double?,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
      occurredAt: identical(occurredAt, _unset)
          ? this.occurredAt
          : occurredAt as DateTime?,
      status: identical(status, _unset) ? this.status : status as String?,
    );
  }
}

class PdfMovementReportMetadata {
  const PdfMovementReportMetadata({
    this.userName,
    this.maskedClabe,
  });

  final String? userName;
  final String? maskedClabe;
}

const _unset = Object();
