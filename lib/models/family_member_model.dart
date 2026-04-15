import 'package:uuid/uuid.dart';

class FamilyMember {
  final String id;
  final String name;
  final String relation;
  final String? dob;
  final String? bloodGroup;
  final String? profilePicPath;
  final String? phone;

  FamilyMember({
    String? id,
    required this.name,
    required this.relation,
    this.dob,
    this.bloodGroup,
    this.profilePicPath,
    this.phone,
  }) : id = id ?? const Uuid().v4();

  FamilyMember copyWith({
    String? name,
    String? relation,
    String? dob,
    String? bloodGroup,
    String? profilePicPath,
    String? phone,
  }) {
    return FamilyMember(
      id: id,
      name: name ?? this.name,
      relation: relation ?? this.relation,
      dob: dob ?? this.dob,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      profilePicPath: profilePicPath ?? this.profilePicPath,
      phone: phone ?? this.phone,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'relation': relation,
        'dob': dob,
        'bloodGroup': bloodGroup,
        'profilePicPath': profilePicPath,
        'phone': phone,
      };

  factory FamilyMember.fromJson(Map<String, dynamic> json) => FamilyMember(
        id: json['id'],
        name: json['name'],
        relation: json['relation'],
        dob: json['dob'],
        bloodGroup: json['bloodGroup'],
        profilePicPath: json['profilePicPath'],
        phone: json['phone'],
      );
}
