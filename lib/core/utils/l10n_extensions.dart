import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations.dart';
import '../../providers/base_provider.dart';
import '../network/api_exception.dart';

extension L10nContext on BuildContext {
  /// Texts in the language picked by the guard.
  AppLocalizations get l10n => AppLocalizations.of(this);

  /// Letter spacing for English only: it breaks up joined Bengali and Hindi
  /// letters.
  double tracking(double spacing) => l10n.localeName == 'en' ? spacing : 0;
}

/// Splits a one-placeholder message around its value, so the value can be
/// styled on its own wherever the language puts it.
(String, String) splitMessage(String Function(String value) message) {
  const marker = '\u0001';
  final text = message(marker);
  final i = text.indexOf(marker);
  return (text.substring(0, i), text.substring(i + 1));
}

extension LocalizedError on BaseProvider {
  /// Last error in the app language, or null when there is none. The server
  /// only answers in English, so known codes are translated here and anything
  /// else shows the server's own message.
  String? errorText(AppLocalizations l) {
    final message = error;
    if (message == null) return null;
    final fromServer = errorStatus != null;
    if (fromServer && l.localeName == 'en') return message;
    return switch (errorCode) {
      ApiException.timeout => l.errorTimeout,
      ApiException.noInternet => l.errorNoInternet,
      ApiException.cancelled => l.errorCancelled,
      ApiException.unexpected => l.errorGeneric,
      ApiException.otpExpired => l.errorOtpExpired,
      'OTP_INVALID' => l.otpIncorrect,
      'OTP_RESEND_COOLDOWN' => l.errorOtpCooldown,
      'UNAUTHENTICATED' || 'TOKEN_EXPIRED' => l.sessionExpired,
      'QR_MISMATCH' || 'QR_UNKNOWN' || 'WRONG_CHECKPOINT' => l.errorWrongQr,
      'WINDOW_CLOSED' || 'VISIT_CLOSED' => l.errorWindowClosed,
      _ => message,
    };
  }
}
