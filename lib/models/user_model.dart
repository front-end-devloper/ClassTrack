class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? studentID;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.studentID,
  });

  Map<String, dynamic> toMap() {
    return {'name': name, 'email': email, 'role': role, 'studentID': studentID};
  }

  factory UserModel.fromMap(String uid, Map<String, dynamic> data) {
    return UserModel(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'student',
      studentID: data['studentID'],
    );
  }
}
