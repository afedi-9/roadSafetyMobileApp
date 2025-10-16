enum UserType { driver, officer, admin }

class User {
  final String id;
  final String email;
  final String phoneNumber;
  final String fullName;
  final UserType userType;
  final String? profileImage;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.email,
    required this.phoneNumber,
    required this.fullName,
    required this.userType,
    this.profileImage,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      phoneNumber: json['phone_number'],
      fullName: json['full_name'],
      userType: _userTypeFromString(json['user_type']),
      profileImage: json['profile_image'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone_number': phoneNumber,
      'full_name': fullName,
      'user_type': _userTypeToString(userType),
      'profile_image': profileImage,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static UserType _userTypeFromString(String type) {
    switch (type) {
      case 'officer':
        return UserType.officer;
      case 'admin':
        return UserType.admin;
      case 'driver':
      default:
        return UserType.driver;
    }
  }

  static String _userTypeToString(UserType type) {
    return type.toString().split('.').last;
  }
}
