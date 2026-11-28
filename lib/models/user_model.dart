class UserModel {
  final int id;
  final String username;
  final String fullName;
  final String role;

  UserModel({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      fullName: map['full_name'],
      role: map['role'],
    );
  }
}