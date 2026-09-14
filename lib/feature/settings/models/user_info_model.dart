class UserInfoModel {
  final String id;
  final String name;
  final String phoneNumber;
  final String image;
  final bool isDeleted;
  final String email;
  final String role;
  final String status;
  final DateTime lastLoginAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserInfoModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.image,
    required this.isDeleted,
    required this.email,
    required this.role,
    required this.status,
    required this.lastLoginAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserInfoModel.fromJson(Map<String, dynamic> json) {
    return UserInfoModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      image: json['image'] ?? '',
      isDeleted: json['is_Deleted'] ?? false,
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      lastLoginAt: DateTime.parse(json['last_login_at']),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'phone_number': phoneNumber,
      'image': image,
      'is_Deleted': isDeleted,
      'email': email,
      'role': role,
      'status': status,
      'last_login_at': lastLoginAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}