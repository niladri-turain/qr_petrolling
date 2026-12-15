import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../services/storage_service.dart';
import 'api_endpoints.dart';
import 'interceptors/api_logger_interceptor.dart';
import 'interceptors/auth_interceptor.dart';

/// Builds the single configured [Dio] instance.
class DioClient {
  DioClient._();

  static Dio create(StorageService storage) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: AppConstants.connectTimeout,
        receiveTimeout: AppConstants.receiveTimeout,
        headers: {'Accept': 'application/json', 'Content-Type': 'application/json'},
      ),
    );

    dio.interceptors.add(AuthInterceptor(storage));
    // Debug only: prints URL, headers, body, response and errors of every call.
    if (kDebugMode) dio.interceptors.add(ApiLoggerInterceptor());
    return dio;
  }
}
