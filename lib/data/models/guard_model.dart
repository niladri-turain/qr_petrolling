/// The signed-in guard (data.guard of otp/verify).
class GuardModel {
  final String id;
  final String fullName;
  final String mobile;
  final String? email;
  final String? employeeCode;
  final String? address;
  final String status;
  final bool phoneVerified;

  GuardModel({
    required this.id,
    required this.fullName,
    required this.mobile,
    this.email,
    this.employeeCode,
    this.address,
    this.status = 'active',
    this.phoneVerified = false,
  });

  factory GuardModel.fromJson(Map<String, dynamic> json) => GuardModel(
    id: json['id']?.toString() ?? '',
    fullName: json['fullName'] as String? ?? '',
    mobile: json['mobile'] as String? ?? '',
    email: json['email'] as String?,
    employeeCode: json['employeeCode'] as String?,
    address: json['address'] as String?,
    status: json['status'] as String? ?? 'active',
    phoneVerified: json['phoneVerified'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'mobile': mobile,
    'email': email,
    'employeeCode': employeeCode,
    'address': address,
    'status': status,
    'phoneVerified': phoneVerified,
  };
}
