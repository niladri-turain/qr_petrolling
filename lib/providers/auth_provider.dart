import 'dart:async';

import '../data/models/guard_model.dart';
import '../data/models/otp_challenge_model.dart';
import '../data/repositories/auth_repository.dart';
import 'base_provider.dart';

class AuthProvider extends BaseProvider {
  final AuthRepository _repo;

  AuthProvider(this._repo);

  OtpChallengeModel? challenge;
  GuardModel? get guard => _repo.guard;
  String get mobile => challenge?.mobile ?? '';

  // Resend countdown (driven by challenge.resendAvailableAt)
  Timer? _timer;
  int secondsLeft = 0;
  bool get canResend => secondsLeft == 0;

  bool get isLoggedIn => _repo.isLoggedIn;

  /// Step 1: request an OTP. Returns true when the challenge is stored.
  Future<bool> requestOtp(String number) async {
    final c = await run(() => _repo.requestOtp(number));
    if (c == null) return false;
    challenge = c;
    _startTimer();
    return true;
  }

  Future<bool> resendOtp() async {
    if (!canResend || mobile.isEmpty) return false;
    return requestOtp(mobile);
  }

  /// Step 2: verify the code. Token and guard are saved by the repository.
  Future<bool> verifyOtp(String otp) async {
    final session = await run(() => _repo.verifyOtp(otp));
    if (session == null) return false;
    _timer?.cancel();
    challenge = null;
    return true;
  }

  void _startTimer() {
    _timer?.cancel();
    secondsLeft = challenge?.resendWaitSeconds ?? 0;
    notifyListeners();
    if (secondsLeft == 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      secondsLeft = challenge?.resendWaitSeconds ?? 0;
      if (secondsLeft <= 0) {
        secondsLeft = 0;
        t.cancel();
      }
      notifyListeners();
    });
  }

  Future<void> logout() async {
    _timer?.cancel();
    challenge = null;
    await run(_repo.logout);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
