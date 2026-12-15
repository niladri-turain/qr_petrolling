/// All API endpoints in one place.
class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'https://qrpetrollingb.smscannon.in/api/v1/';

  // Auth
  static const String requestOtp = 'guard/auth/otp/request'; // also used to resend
  static const String verifyOtp = 'guard/auth/otp/verify';
  static const String logout = 'guard/auth/logout';
  static const String profile = 'guard/me'; // GET, needs Bearer token

  // Duties (Bearer token)
  static const String today = 'guard/today'; // dashboard: now / next / recent
  static const String duties = 'guard/duties';
  static const String history = 'guard/history'; // ?page=1&pageSize=20
  static const String scans = 'guard/scans'; // POST {visitId, qrToken, requestId}
  static String duty(String id) => 'guard/duties/$id';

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
