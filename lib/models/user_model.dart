import 'package:uuid/uuid.dart';

class UserModel {
  final String id;
  final String name;
  final String phone;
  final String? bloodGroup;
  final String? dob;
  final String? profilePicPath;
  final String? email;

  UserModel({
    String? id,
    required this.name,
    required this.phone,
    this.bloodGroup,
    this.dob,
    this.profilePicPath,
    this.email,
  }) : id = id ?? const Uuid().v4();

  UserModel copyWith({
    String? name,
    String? phone,
    String? bloodGroup,
    String? dob,
    String? profilePicPath,
    String? email,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      dob: dob ?? this.dob,
      profilePicPath: profilePicPath ?? this.profilePicPath,
      email: email ?? this.email,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'bloodGroup': bloodGroup,
    'dob': dob,
    'profilePicPath': profilePicPath,
    'email': email,
  };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    phone: json['phone'],
    bloodGroup: json['bloodGroup'],
    dob: json['dob'],
    profilePicPath: json['profilePicPath'],
    email: json['email'],
  );
}
