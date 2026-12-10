import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code; // server error code, e.g. OTP_INVALID

  ApiException(this.message, {this.statusCode, this.code});

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException('Connection timed out. Please try again.');
      case DioExceptionType.connectionError:
        return ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return ApiException('Request cancelled.');
      case DioExceptionType.badResponse:
        // Server format: {"error": {"code": "...", "message": "..."}}
        final data = e.response?.data;
        final err = data is Map ? (data['error'] is Map ? data['error'] as Map : data) : null;
        final msg = err?['message']?.toString() ?? 'Something went wrong.';
        return ApiException(
          msg,
          statusCode: e.response?.statusCode,
          code: err?['code']?.toString(),
        );
      default:
        return ApiException('Unexpected error occurred.');
    }
  }

  @override
  String toString() => message;
}
