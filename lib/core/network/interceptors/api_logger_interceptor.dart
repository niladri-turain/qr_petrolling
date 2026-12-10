import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Prints every request, response and error to the debug console.
///
/// Each line starts with `[API]` so it is easy to filter in logcat /
/// the IDE console. Added only in debug builds (see DioClient).
class ApiLoggerInterceptor extends Interceptor {
  static const _startKey = '_api_log_start';
  static const _tag = '[API]';
  static const _encoder = JsonEncoder.withIndent('  ');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startKey] = DateTime.now();
    _block('▶ REQUEST ${options.method} ${options.uri}', [
      if (options.queryParameters.isNotEmpty) ('Query', options.queryParameters),
      ('Headers', _safeHeaders(options.headers)),
      if (options.data != null) ('Body', options.data),
    ]);
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final o = response.requestOptions;
    _block(
      '◀ RESPONSE ${response.statusCode} ${o.method} ${o.uri} (${_elapsed(o)})',
      [('Response', response.data)],
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final o = err.requestOptions;
    final status = err.response?.statusCode;
    _block('✖ ERROR ${status ?? '-'} ${o.method} ${o.uri} (${_elapsed(o)})', [
      ('Type', err.type.name),
      // Dio's own text for bad responses is long boilerplate; the body says more.
      if (err.message != null && err.response == null) ('Message', err.message),
      if (err.error != null && err.response == null) ('Cause', err.error.toString()),
      if (err.response?.data != null) ('Response', err.response!.data),
    ]);
    handler.next(err);
  }

  // ---------------------------------------------------------------------------

  String _elapsed(RequestOptions o) {
    final start = o.extra[_startKey];
    if (start is! DateTime) return '? ms';
    return '${DateTime.now().difference(start).inMilliseconds} ms';
  }

  /// Hides most of the bearer token so logs can be shared safely.
  Map<String, dynamic> _safeHeaders(Map<String, dynamic> headers) {
    return headers.map((k, v) {
      if (k.toLowerCase() == 'authorization' && v is String && v.length > 20) {
        return MapEntry(k, '${v.substring(0, 18)}…(${v.length} chars)');
      }
      return MapEntry(k, v);
    });
  }

  String _pretty(Object? data) {
    if (data == null) return 'null';
    if (data is Map || data is List) {
      try {
        return _encoder.convert(data);
      } catch (_) {}
    }
    if (data is String) {
      try {
        return _encoder.convert(jsonDecode(data));
      } catch (_) {
        return data;
      }
    }
    return data.toString();
  }

  void _block(String title, List<(String, Object?)> sections) {
    final lines = <String>['┌─── $title'];
    for (final (label, value) in sections) {
      final text = _pretty(value).split('\n');
      lines.add('│ $label: ${text.first}');
      for (final l in text.skip(1)) {
        lines.add('│   $l');
      }
    }
    lines.add('└───');
    for (final line in lines) {
      // Logcat cuts very long lines, so print in chunks.
      for (var i = 0; i < line.length; i += 800) {
        debugPrint('$_tag ${line.substring(i, (i + 800).clamp(0, line.length))}');
      }
    }
  }
}
