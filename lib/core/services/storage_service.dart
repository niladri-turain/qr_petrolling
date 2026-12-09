import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// Local key-value storage (token, cached user).
class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  String? get token => _prefs.getString(StorageKeys.accessToken);
  Future<void> saveToken(String token) => _prefs.setString(StorageKeys.accessToken, token);

  bool get isLoggedIn => (token ?? '').isNotEmpty;

  Future<void> clear() async {
    await _prefs.remove(StorageKeys.accessToken);
    await _prefs.remove(StorageKeys.user);
  }
}
