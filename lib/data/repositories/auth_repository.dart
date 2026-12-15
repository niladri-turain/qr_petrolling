import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/api_service.dart';
import '../../core/services/storage_service.dart';
import '../models/auth_session_model.dart';
import '../models/guard_model.dart';
import '../models/otp_challenge_model.dart';

class AuthRepository {
  final ApiService _api;
  final StorageService _storage;

  AuthRepository(this._api, this._storage);

  bool get isLoggedIn => _storage.isLoggedIn;
  GuardModel? get guard => _storage.guard;
  OtpChallengeModel? get savedChallenge => _storage.otpChallenge;

  /// Sends (or resends) the OTP and stores the challenge locally.
  Future<OtpChallengeModel> requestOtp(String mobile) async {
    final res = await _api.post(ApiEndpoints.requestOtp, data: {'mobile': mobile});
    final challenge = OtpChallengeModel.fromJson(
      res['data']['challenge'] as Map<String, dynamic>,
    ).withMobile(mobile);
    await _storage.saveOtpChallenge(challenge);
    return challenge;
  }

  /// Verifies the code against the stored challenge, then saves token + guard.
  Future<AuthSessionModel> verifyOtp(String otp) async {
    final challenge = _storage.otpChallenge;
    if (challenge == null) {
      throw ApiException(
        'OTP session expired. Please request a new code.',
        code: ApiException.otpExpired,
      );
    }
    final res = await _api.post(
      ApiEndpoints.verifyOtp,
      data: {'mobile': challenge.mobile, 'challengeId': challenge.challengeId, 'otp': otp},
    );
    final session = AuthSessionModel.fromJson(res['data'] as Map<String, dynamic>);
    await _storage.saveSession(session);
    await _storage.clearOtpChallenge();
    return session;
  }

  Future<void> logout() async {
    try {
      await _api.post(ApiEndpoints.logout);
    } catch (_) {
      // Sign out locally even if the server call fails (offline / expired token).
    } finally {
      await _storage.clear();
    }
  }
}
