import '../../core/network/api_endpoints.dart';
import '../../core/network/api_service.dart';
import '../../core/services/storage_service.dart';
import '../models/guard_model.dart';

class ProfileRepository {
  final ApiService _api;
  final StorageService _storage;

  ProfileRepository(this._api, this._storage);

  /// Last saved guard, shown instantly while the API loads.
  GuardModel? get cachedGuard => _storage.guard;

  /// GET guard/me (token added by AuthInterceptor). Updates the local copy.
  Future<GuardModel> getProfile() async {
    final res = await _api.get(ApiEndpoints.profile);
    final guard = GuardModel.fromJson(res['data']['guard'] as Map<String, dynamic>);
    await _storage.saveGuard(guard);
    return guard;
  }
}
