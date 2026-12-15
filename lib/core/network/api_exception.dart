import 'package:dio/dio.dart';

class ApiException implements Exception {
  // Codes for problems found on the phone, not reported by the server.
  static const String timeout = 'APP_TIMEOUT';
  static const String noInternet = 'APP_NO_INTERNET';
  static const String cancelled = 'APP_CANCELLED';
  static const String unexpected = 'APP_UNEXPECTED';
  static const String otpExpired = 'APP_OTP_EXPIRED';

  final String message;
  final int? statusCode;
  final String? code; // server error code, e.g. OTP_INVALID

  ApiException(this.message, {this.statusCode, this.code});

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Connection timed out. Please try again.', code: timeout);
      case DioExceptionType.connectionError:
        return ApiException('No internet connection.', code: noInternet);
      case DioExceptionType.cancel:
        return ApiException('Request cancelled.', code: cancelled);
      case DioExceptionType.badResponse:
        // Server format: {"error": {"code": "...", "message": "..."}}
        final data = e.response?.data;
        final err = data is Map ? (data['error'] is Map ? data['error'] as Map : data) : null;
        final msg = err?['message']?.toString() ?? 'Something went wrong.';
        return ApiException(
          msg,
          statusCode: e.response?.statusCode,
          code: err?['code']?.toString() ?? (err?['message'] == null ? unexpected : null),
        );
      default:
        return ApiException('Unexpected error occurred.', code: unexpected);
    }
  }

  @override
  String toString() => message;
}
