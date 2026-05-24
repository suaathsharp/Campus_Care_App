enum UserRole { student, admin }

class UserModel {
  final String id;
  String firstName;
  String lastName;
  final String email;
  String phone;
  final String studentId;
  String department;
  final UserRole role;
  String hostelRoom;
  String? avatarPath;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.studentId,
    required this.department,
    required this.role,
    required this.hostelRoom,
    this.avatarPath,
  });

  String get fullName => '$firstName $lastName';
  bool get isAdmin => role == UserRole.admin;

  // ── Firebase Serialization ────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'studentId': studentId,
    'department': department,
    'role': role.name,
    'hostelRoom': hostelRoom,
    'avatarPath': avatarPath,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'] as String,
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String,
    studentId: json['studentId'] as String,
    department: json['department'] as String,
    role: UserRole.values.firstWhere(
      (r) => r.name == json['role'],
      orElse: () => UserRole.student,
    ),
    hostelRoom: json['hostelRoom'] as String,
    avatarPath: json['avatarPath'] as String?,
  );
}