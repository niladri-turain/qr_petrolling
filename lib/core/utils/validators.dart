import '../../l10n/app_localizations.dart';

class Validators {
  Validators._();

  static final RegExp _indianMobile = RegExp(r'^[6-9]\d{9}$');

  /// Indian mobile number: 10 digits starting with 6-9.
  static bool isValidMobile(String value) => _indianMobile.hasMatch(value.trim());

  /// Returns an error message, or null when the number is valid.
  static String? mobile(String value, AppLocalizations l) {
    final v = value.trim();
    if (v.isEmpty) return l.enterMobile;
    if (!isValidMobile(v)) return l.invalidMobile;
    return null;
  }
}
