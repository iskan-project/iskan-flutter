class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String role; // مثال: SEEKER, OWNER, ADMIN
  final bool isEmailVerified;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.isEmailVerified = false,
  });

  bool get isSeeker => role.toUpperCase() == 'SEEKER';
  bool get isOwner => role.toUpperCase() == 'OWNER';
  bool get isAdmin => role.toUpperCase() == 'ADMIN';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final data = (json['user'] is Map<String, dynamic>)
        ? json['user'] as Map<String, dynamic>
        : json;

    return UserModel(
      id: (data['id'] ?? data['_id'] ?? '').toString(),
      fullName: (data['fullName'] ?? data['full_name'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      role: (data['role'] ?? 'SEEKER').toString(),
      isEmailVerified: (data['isEmailVerified'] ?? data['emailVerified'] ?? false) == true,
    );
  }
}
