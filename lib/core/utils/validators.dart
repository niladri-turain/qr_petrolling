class Validators {
  Validators._();

  static final RegExp _indianMobile = RegExp(r'^[6-9]\d{9}$');

  /// Indian mobile number: 10 digits starting with 6-9.
  static bool isValidMobile(String value) => _indianMobile.hasMatch(value.trim());

  /// Returns an error message, or null when the number is valid.
  static String? mobile(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Please enter your mobile number';
    if (!isValidMobile(v)) return 'Enter a valid 10-digit mobile number';
    return null;
  }
}
