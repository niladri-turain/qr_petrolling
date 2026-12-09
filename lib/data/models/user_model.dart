class UserModel {
  final int id;
  final String name;
  final String mobile;
  final String? avatar;

  UserModel({required this.id, required this.name, required this.mobile, this.avatar});

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        name: json['name'] as String? ?? '',
        mobile: json['mobile'] as String? ?? '',
        avatar: json['avatar'] as String?,
      );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'mobile': mobile, 'avatar': avatar};
}
