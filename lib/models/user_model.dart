import 'package:cloud_firestore/cloud_firestore.dart';

enum UserRole { employer, student }

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String? profileUrl;
  final UserRole? userRole;
  final DateTime? createdAt;
  final bool isProfileCompleted;

  new({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    this.profileUrl,
    this.userRole,
    this.createdAt,
    this.isProfileCompleted = false,
  });

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? profileUrl,
    UserRole? userRole,
    DateTime? createdAt,
    bool? isProfileCompleted,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileUrl: profileUrl ?? this.profileUrl,
      userRole: userRole ?? this.userRole,
      createdAt: createdAt ?? this.createdAt,
      isProfileCompleted: isProfileCompleted ?? this.isProfileCompleted,
    );
  }

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return UserModel(
      uid: data['uid'] ?? "",
      name: data['name'] ?? "",
      email: data['email'] ?? "",
      phone: data['phone'] ?? "",
      profileUrl: data['profileUrl'] ?? "",
      userRole: data['userRole'] == UserRole.student.name
          ? UserRole.student
          : UserRole.employer,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      isProfileCompleted: data['isProfileCompleted'] == true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'profileUrl': profileUrl,
      'userRole': userRole?.name,
      'isProfileCompleted': isProfileCompleted,
    };
  }
}
