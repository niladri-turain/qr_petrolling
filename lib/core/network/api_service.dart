import 'package:dio/dio.dart';

import 'api_exception.dart';

/// Thin wrapper around [Dio]. Every call returns decoded JSON or throws [ApiException].
class ApiService {
  final Dio _dio;

  ApiService(this._dio);

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) =>
      _request(() => _dio.get(path, queryParameters: query));

  Future<dynamic> post(String path, {dynamic data, Map<String, dynamic>? query}) =>
      _request(() => _dio.post(path, data: data, queryParameters: query));

  Future<dynamic> put(String path, {dynamic data}) =>
      _request(() => _dio.put(path, data: data));

  Future<dynamic> delete(String path, {dynamic data}) =>
      _request(() => _dio.delete(path, data: data));

  Future<dynamic> _request(Future<Response> Function() call) async {
    try {
      final res = await call();
      return res.data;
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
