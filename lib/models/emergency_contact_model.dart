import 'package:uuid/uuid.dart';

class EmergencyContact {
  final String id;
  final String name;
  final String phone;
  final String relation;
  final DateTime createdAt;

  EmergencyContact({
    String? id,
    required this.name,
    required this.phone,
    required this.relation,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'phone': phone,
        'relation': relation,
        'createdAt': createdAt.toIso8601String(),
      };

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(
        id: json['id'],
        name: json['name'],
        phone: json['phone'],
        relation: json['relation'],
        createdAt: DateTime.parse(json['createdAt']),
      );
}
