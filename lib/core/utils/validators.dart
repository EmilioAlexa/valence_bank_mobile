/// Centralized form validation logic for Valence Mobile.
///
/// Keeping validators here (instead of inline in each form) means PIN and
/// account-number rules stay consistent across transaction flows.
class Validators {
  Validators._();

  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) return 'Phone number is required';
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length < 8 || digitsOnly.length > 15) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  static String? pin(String? value, {int length = 4}) {
    if (value == null || value.isEmpty) return 'PIN is required';
    if (value.length != length) return 'PIN must be $length digits';
    if (!RegExp(r'^\d+$').hasMatch(value)) return 'PIN must contain digits only';
    return null;
  }

  static String? accountNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Account number is required';
    if (!RegExp(r'^\d{8,17}$').hasMatch(value.trim())) {
      return 'Enter a valid account number';
    }
    return null;
  }

  static String? amount(String? value, {double? min, double? max}) {
    if (value == null || value.trim().isEmpty) return 'Amount is required';
    final parsed = double.tryParse(value.replaceAll(',', ''));
    if (parsed == null) return 'Enter a valid amount';
    if (parsed <= 0) return 'Amount must be greater than zero';
    if (min != null && parsed < min) return 'Minimum amount is $min';
    if (max != null && parsed > max) return 'Maximum amount is $max';
    return null;
  }
}
