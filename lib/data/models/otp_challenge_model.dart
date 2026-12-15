/// Response of POST guard/auth/otp/request -> data.challenge
class OtpChallengeModel {
  final String challengeId;
  final DateTime? expiresAt;
  final DateTime? resendAvailableAt;
  final String otpMode; // e.g. "fixed" on the dev server
  final String mobile; // the number the code was sent to (kept for verify)

  OtpChallengeModel({
    required this.challengeId,
    this.expiresAt,
    this.resendAvailableAt,
    this.otpMode = '',
    this.mobile = '',
  });

  factory OtpChallengeModel.fromJson(Map<String, dynamic> json) => OtpChallengeModel(
    challengeId: json['challengeId'] as String? ?? '',
    expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '')?.toLocal(),
    resendAvailableAt: DateTime.tryParse(json['resendAvailableAt'] as String? ?? '')?.toLocal(),
    otpMode: json['otpMode'] as String? ?? '',
    mobile: json['mobile'] as String? ?? '',
  );

  OtpChallengeModel withMobile(String m) => OtpChallengeModel(
    challengeId: challengeId,
    expiresAt: expiresAt,
    resendAvailableAt: resendAvailableAt,
    otpMode: otpMode,
    mobile: m,
  );

  Map<String, dynamic> toJson() => {
    'challengeId': challengeId,
    'expiresAt': expiresAt?.toUtc().toIso8601String(),
    'resendAvailableAt': resendAvailableAt?.toUtc().toIso8601String(),
    'otpMode': otpMode,
    'mobile': mobile,
  };

  /// Seconds until the resend button unlocks (0 when it can be used).
  int get resendWaitSeconds {
    final at = resendAvailableAt;
    if (at == null) return 0;
    final s = at.difference(DateTime.now()).inSeconds;
    return s < 0 ? 0 : s;
  }
}
