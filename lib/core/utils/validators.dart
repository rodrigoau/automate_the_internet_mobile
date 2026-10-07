/// Form validators. Each returns `null` when valid or an error message,
/// which is what [FormField.validator] expects.
abstract final class Validators {
  static final _emailRegex = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static final _phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
  static final _urlRegex = RegExp(r'^https?://[\w-]+(\.[\w-]+)+([/?#].*)?$');

  static String? required(String? value, {String field = 'This field'}) {
    if (value == null || value.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, field: 'Email');
    if (requiredError != null) return requiredError;
    if (!_emailRegex.hasMatch(value!.trim())) return 'Enter a valid email';
    return null;
  }

  static String? password(String? value) {
    final requiredError = required(value, field: 'Password');
    if (requiredError != null) return requiredError;
    final unmet = PasswordRules.unmet(value!);
    if (unmet.isNotEmpty) return 'Password must have ${unmet.first.label}';
    return null;
  }

  static String? Function(String?) match(
    String Function() other, {
    String message = 'Passwords do not match',
  }) {
    return (value) {
      final requiredError = required(value, field: 'Confirmation');
      if (requiredError != null) return requiredError;
      return value == other() ? null : message;
    };
  }

  static String? phone(String? value) {
    final requiredError = required(value, field: 'Phone');
    if (requiredError != null) return requiredError;
    final digits = value!.replaceAll(RegExp(r'[\s()-]'), '');
    return _phoneRegex.hasMatch(digits) ? null : 'Enter a valid phone number';
  }

  static String? optionalUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return _urlRegex.hasMatch(value.trim()) ? null : 'Enter a valid URL';
  }

  static String? intInRange(String? value, int min, int max, String field) {
    final requiredError = required(value, field: field);
    if (requiredError != null) return requiredError;
    final parsed = int.tryParse(value!.trim());
    if (parsed == null) return '$field must be a number';
    if (parsed < min || parsed > max) {
      return '$field must be between $min and $max';
    }
    return null;
  }

  static String? cardNumber(String? value) {
    final requiredError = required(value, field: 'Card number');
    if (requiredError != null) return requiredError;
    final digits = value!.replaceAll(' ', '');
    if (digits.length < 13 || digits.length > 19) {
      return 'Card number must have 13 to 19 digits';
    }
    return luhn(digits) ? null : 'Card number is invalid';
  }

  static String? expiry(String? value, {DateTime? now}) {
    final requiredError = required(value, field: 'Expiry date');
    if (requiredError != null) return requiredError;
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(value!);
    if (match == null) return 'Use MM/YY';
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    if (month < 1 || month > 12) return 'Invalid month';
    final today = now ?? DateTime.now();
    final endOfMonth = DateTime(year, month + 1);
    return endOfMonth.isAfter(today) ? null : 'Card has expired';
  }

  static String? cvv(String? value) {
    final requiredError = required(value, field: 'CVV');
    if (requiredError != null) return requiredError;
    return RegExp(r'^\d{3,4}$').hasMatch(value!)
        ? null
        : 'CVV must be 3-4 digits';
  }

  static bool luhn(String digits) {
    var sum = 0;
    var alternate = false;
    for (var i = digits.length - 1; i >= 0; i--) {
      var n = int.tryParse(digits[i]);
      if (n == null) return false;
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }
}

enum PasswordRules {
  length('at least 8 characters'),
  upper('an uppercase letter'),
  lower('a lowercase letter'),
  digit('a number'),
  special('a special character');

  const PasswordRules(this.label);

  final String label;

  bool isMetBy(String value) => switch (this) {
    PasswordRules.length => value.length >= 8,
    PasswordRules.upper => value.contains(RegExp('[A-Z]')),
    PasswordRules.lower => value.contains(RegExp('[a-z]')),
    PasswordRules.digit => value.contains(RegExp('[0-9]')),
    PasswordRules.special => value.contains(RegExp(r'[^A-Za-z0-9]')),
  };

  static List<PasswordRules> unmet(String value) =>
      values.where((rule) => !rule.isMetBy(value)).toList();
}
