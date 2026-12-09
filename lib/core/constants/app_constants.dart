class AppConstants {
  AppConstants._();

  static const Duration splashDuration = Duration(seconds: 2);
  static const int otpLength = 4;
  static const int otpResendSeconds = 60;
  static const Duration defaultReminderInterval = Duration(minutes: 30);

  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
