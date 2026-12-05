class UserModel {
  int id;
  String username;
  String fullName;
  String role;

  UserModel({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
  });

  static UserModel fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'],
      fullName: map['full_name'],
      role: map['role'],
    );
  }
}
