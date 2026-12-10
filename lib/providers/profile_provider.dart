import '../data/models/guard_model.dart';
import '../data/repositories/profile_repository.dart';
import 'base_provider.dart';

class ProfileProvider extends BaseProvider {
  final ProfileRepository _repo;

  ProfileProvider(this._repo) : guard = _repo.cachedGuard;

  GuardModel? guard;

  /// True when the server said the token is no longer valid.
  bool get sessionExpired => errorStatus == 401;

  Future<void> load() async {
    final g = await run(_repo.getProfile);
    if (g != null) guard = g;
    notifyListeners();
  }
}
