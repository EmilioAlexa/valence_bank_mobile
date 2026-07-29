class Transaction {
  const Transaction._(this._json);

  final Map<String, dynamic> _json;

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction._(Map.unmodifiable(json));
  }

  Map<String, dynamic> toJson() => Map<String, dynamic>.from(_json);

  Transaction copyWith({Map<String, dynamic>? json}) {
    return Transaction._(Map.unmodifiable(json ?? _json));
  }
}
