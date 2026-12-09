import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../constants/app_constants.dart';
import '../services/storage_service.dart';
import 'api_endpoints.dart';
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
    if (kDebugMode) {
      dio.interceptors.add(PrettyDioLogger(requestBody: true, responseBody: true));
    }
    return dio;
  }
}
