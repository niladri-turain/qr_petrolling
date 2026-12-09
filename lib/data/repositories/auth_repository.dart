import '../../core/network/api_endpoints.dart';
import '../../core/network/api_service.dart';
import '../../core/services/storage_service.dart';
import '../models/user_model.dart';

class AuthRepository {
  final ApiService _api;
  final StorageService _storage;

  AuthRepository(this._api, this._storage);

  bool get isLoggedIn => _storage.isLoggedIn;

  Future<void> sendOtp(String mobile) =>
      _api.post(ApiEndpoints.sendOtp, data: {'mobile': mobile});

  Future<void> resendOtp(String mobile) =>
      _api.post(ApiEndpoints.resendOtp, data: {'mobile': mobile});

  Future<UserModel> verifyOtp(String mobile, String otp) async {
    final res = await _api.post(ApiEndpoints.verifyOtp, data: {'mobile': mobile, 'otp': otp});
    // TODO: adjust keys to the real response.
    await _storage.saveToken(res['data']['token'] as String);
    return UserModel.fromJson(res['data']['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    try {
      await _api.post(ApiEndpoints.logout);
    } finally {
      await _storage.clear();
    }
  }
}
