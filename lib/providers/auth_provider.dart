import 'dart:async';

import '../core/constants/app_constants.dart';
import '../data/models/user_model.dart';
import '../data/repositories/auth_repository.dart';
import 'base_provider.dart';

class AuthProvider extends BaseProvider {
  final AuthRepository _repo;

  AuthProvider(this._repo);

  UserModel? user;
  String mobile = '';

  // OTP resend countdown
  Timer? _timer;
  int secondsLeft = 0;
  bool get canResend => secondsLeft == 0;

  bool get isLoggedIn => _repo.isLoggedIn;

  Future<bool> sendOtp(String number) async {
    mobile = number;
    final ok = await run(() => _repo.sendOtp(number).then((_) => true));
    if (ok == true) startTimer();
    return ok == true;
  }

  Future<void> resendOtp() async {
    if (!canResend) return;
    final ok = await run(() => _repo.resendOtp(mobile).then((_) => true));
    if (ok == true) startTimer();
  }

  Future<bool> verifyOtp(String otp) async {
    user = await run(() => _repo.verifyOtp(mobile, otp));
    return user != null;
  }

  void startTimer() {
    _timer?.cancel();
    secondsLeft = AppConstants.otpResendSeconds;
    notifyListeners();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      secondsLeft--;
      if (secondsLeft <= 0) {
        secondsLeft = 0;
        t.cancel();
      }
      notifyListeners();
    });
  }

  Future<void> logout() => _repo.logout();

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
