import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';

enum ViewState { idle, loading, success, error }

/// Common loading / error handling for all providers.
abstract class BaseProvider extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  String? _error;
  int? _errorStatus;
  String? _errorCode;

  ViewState get state => _state;
  String? get error => _error;

  /// HTTP status of the last failed call (e.g. 401 when the token expired).
  int? get errorStatus => _errorStatus;

  /// Error code from the server or [ApiException], used to translate [error].
  String? get errorCode => _errorCode;
  bool get isLoading => _state == ViewState.loading;

  void setState(ViewState s, {String? error, int? errorStatus, String? errorCode}) {
    _state = s;
    _error = error;
    _errorStatus = errorStatus;
    _errorCode = errorCode;
    notifyListeners();
  }

  /// Runs [task] with loading/error state. Returns null on failure.
  Future<T?> run<T>(Future<T> Function() task) async {
    setState(ViewState.loading);
    try {
      final result = await task();
      setState(ViewState.success);
      return result;
    } on ApiException catch (e) {
      setState(ViewState.error, error: e.message, errorStatus: e.statusCode, errorCode: e.code);
    } catch (e) {
      debugPrint('Unexpected error: $e');
      setState(ViewState.error, error: e.toString(), errorCode: ApiException.unexpected);
    }
    return null;
  }
}
