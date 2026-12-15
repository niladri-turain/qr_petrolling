import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/auth_session_model.dart';
import '../../data/models/guard_model.dart';
import '../../data/models/otp_challenge_model.dart';
import '../constants/app_language.dart';
import '../constants/storage_keys.dart';

/// Local key-value storage: OTP challenge, token and the signed-in guard.
class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // ---- OTP challenge (from otp/request) ----
  OtpChallengeModel? get otpChallenge =>
      _readJson(StorageKeys.otpChallenge, OtpChallengeModel.fromJson);

  Future<void> saveOtpChallenge(OtpChallengeModel c) =>
      _prefs.setString(StorageKeys.otpChallenge, jsonEncode(c.toJson()));

  Future<void> clearOtpChallenge() => _prefs.remove(StorageKeys.otpChallenge);

  // ---- Session (from otp/verify) ----
  String? get token => _prefs.getString(StorageKeys.accessToken);

  DateTime? get tokenExpiresAt =>
      DateTime.tryParse(_prefs.getString(StorageKeys.tokenExpiresAt) ?? '');

  GuardModel? get guard => _readJson(StorageKeys.guard, GuardModel.fromJson);

  bool get isLoggedIn {
    final exp = tokenExpiresAt;
    return (token ?? '').isNotEmpty && (exp == null || exp.isAfter(DateTime.now()));
  }

  Future<void> saveSession(AuthSessionModel s) async {
    await _prefs.setString(StorageKeys.accessToken, s.accessToken);
    if (s.expiresAt != null) {
      await _prefs.setString(StorageKeys.tokenExpiresAt, s.expiresAt!.toIso8601String());
    }
    await _prefs.setString(StorageKeys.guard, jsonEncode(s.guard.toJson()));
  }

  /// Updates the cached guard (e.g. after GET guard/me).
  Future<void> saveGuard(GuardModel g) =>
      _prefs.setString(StorageKeys.guard, jsonEncode(g.toJson()));

  // ---- Language (kept after logout) ----
  AppLanguage get language => AppLanguage.fromCode(_prefs.getString(StorageKeys.language));

  Future<void> saveLanguage(AppLanguage l) => _prefs.setString(StorageKeys.language, l.code);

  /// True once the first-launch language screen has been completed.
  bool get languageConfirmed => _prefs.getBool(StorageKeys.languageConfirmed) ?? false;

  Future<void> confirmLanguage() => _prefs.setBool(StorageKeys.languageConfirmed, true);

  Future<void> clear() async {
    await _prefs.remove(StorageKeys.accessToken);
    await _prefs.remove(StorageKeys.tokenExpiresAt);
    await _prefs.remove(StorageKeys.guard);
    await _prefs.remove(StorageKeys.otpChallenge);
  }

  T? _readJson<T>(String key, T Function(Map<String, dynamic>) parse) {
    final raw = _prefs.getString(key);
    if (raw == null) return null;
    try {
      return parse(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}
