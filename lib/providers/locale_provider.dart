import 'package:flutter/foundation.dart';

import '../core/constants/app_language.dart';
import '../core/services/storage_service.dart';

/// App-wide language. Changing it rebuilds every screen in that language.
class LocaleProvider extends ChangeNotifier {
  final StorageService _storage;

  LocaleProvider(this._storage) : _language = _storage.language;

  AppLanguage _language;
  AppLanguage get language => _language;

  /// False until the guard has been through the first-launch language screen.
  bool get isConfirmed => _storage.languageConfirmed;

  Future<void> select(AppLanguage l) async {
    if (l != _language) {
      _language = l;
      notifyListeners();
    }
    await _storage.saveLanguage(l);
  }

  Future<void> confirm() async {
    await _storage.saveLanguage(_language);
    await _storage.confirmLanguage();
  }
}
