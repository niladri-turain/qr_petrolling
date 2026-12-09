import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';

enum ViewState { idle, loading, success, error }

/// Common loading / error handling for all providers.
abstract class BaseProvider extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  String? _error;

  ViewState get state => _state;
  String? get error => _error;
  bool get isLoading => _state == ViewState.loading;

  void setState(ViewState s, {String? error}) {
    _state = s;
    _error = error;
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
      setState(ViewState.error, error: e.message);
    } catch (e) {
      setState(ViewState.error, error: e.toString());
    }
    return null;
  }
}
