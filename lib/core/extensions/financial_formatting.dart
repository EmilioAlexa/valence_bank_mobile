extension MoneyFormatting on num {
  String toCurrency({String symbol = r'$'}) {
    final fixed = toStringAsFixed(2);
    final parts = fixed.split('.');
    final digits = parts.first.replaceFirst('-', '');
    final grouped = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        grouped.write(',');
      }
      grouped.write(digits[index]);
    }
    final sign = this < 0 ? '-' : '';
    return '$sign$symbol$grouped.${parts.last}';
  }
}

extension CardNumberFormatting on String {
  String get maskedCardNumber {
    final digits = replaceAll(RegExp(r'\s'), '');
    if (digits.isEmpty) return '••••';
    final visible =
        digits.length <= 4 ? digits : digits.substring(digits.length - 4);
    return '•••• •••• •••• $visible';
  }

  String get initials {
    final words = trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .toList(growable: false);
    if (words.isEmpty) return '?';
    return words.map((word) => word[0].toUpperCase()).join();
  }
}
