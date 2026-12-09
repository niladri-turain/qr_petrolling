import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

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
        final data = e.response?.data;
        final msg = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Something went wrong.';
        return ApiException(msg, statusCode: e.response?.statusCode);
      default:
        return ApiException('Unexpected error occurred.');
    }
  }

  @override
  String toString() => message;
}
