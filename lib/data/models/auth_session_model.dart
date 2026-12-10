import 'guard_model.dart';

/// Response of POST guard/auth/otp/verify -> data
class AuthSessionModel {
  final String accessToken;
  final String tokenType;
  final int expiresIn; // seconds
  final DateTime? expiresAt;
  final String accountStatus;
  final GuardModel guard;

  AuthSessionModel({
    required this.accessToken,
    this.tokenType = 'Bearer',
    this.expiresIn = 0,
    this.expiresAt,
    this.accountStatus = 'active',
    required this.guard,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) => AuthSessionModel(
    accessToken: json['accessToken'] as String? ?? '',
    tokenType: json['tokenType'] as String? ?? 'Bearer',
    expiresIn: json['expiresIn'] as int? ?? 0,
    expiresAt: DateTime.tryParse(json['expiresAt'] as String? ?? '')?.toLocal(),
    accountStatus: json['accountStatus'] as String? ?? 'active',
    guard: GuardModel.fromJson(json['guard'] as Map<String, dynamic>? ?? const {}),
  );
}
