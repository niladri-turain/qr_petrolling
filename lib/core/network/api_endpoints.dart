/// All API endpoints in one place.
/// TODO: replace [baseUrl] with the real server URL.
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://api.example.com/api/v1/';

  // Auth
  static const String sendOtp = 'auth/send-otp';
  static const String verifyOtp = 'auth/verify-otp';
  static const String resendOtp = 'auth/resend-otp';
  static const String logout = 'auth/logout';
  static const String profile = 'guard/profile';

  // Tasks
  static const String todayTask = 'guard/tasks/today';
  static String taskDetails(int taskId) => 'guard/tasks/$taskId';
  static String slotCheckpoints(int taskId, int slotId) =>
      'guard/tasks/$taskId/slots/$slotId/checkpoints';

  // Scan
  static const String scanCheckpoint = 'guard/scan';

  // Report
  static const String report = 'guard/reports';
}
