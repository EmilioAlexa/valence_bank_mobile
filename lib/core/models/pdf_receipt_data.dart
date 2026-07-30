class PdfReceiptData {
  const PdfReceiptData({
    required this.title,
    required this.amount,
    required this.reference,
    this.description,
    this.recipientName,
    this.operationDateTime,
  });

  final String title;
  final double amount;
  final String reference;
  final String? description;
  final String? recipientName;
  final DateTime? operationDateTime;

  factory PdfReceiptData.fromJson(Map<String, dynamic> json) {
    return PdfReceiptData(
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      reference: json['reference'] as String,
      description: json['description'] as String?,
      recipientName: json['recipientName'] as String?,
      operationDateTime: json['operationDateTime'] == null
          ? null
          : DateTime.parse(json['operationDateTime'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'amount': amount,
      'reference': reference,
      if (description != null) 'description': description,
      if (recipientName != null) 'recipientName': recipientName,
      if (operationDateTime != null)
        'operationDateTime': operationDateTime!.toIso8601String(),
    };
  }

  PdfReceiptData copyWith({
    String? title,
    double? amount,
    String? reference,
    Object? description = _unset,
    Object? recipientName = _unset,
    Object? operationDateTime = _unset,
  }) {
    return PdfReceiptData(
      title: title ?? this.title,
      amount: amount ?? this.amount,
      reference: reference ?? this.reference,
      description: identical(description, _unset)
          ? this.description
          : description as String?,
      recipientName: identical(recipientName, _unset)
          ? this.recipientName
          : recipientName as String?,
      operationDateTime: identical(operationDateTime, _unset)
          ? this.operationDateTime
          : operationDateTime as DateTime?,
    );
  }
}

const _unset = Object();
