import 'package:uuid/uuid.dart';

class VitalEntry {
  final String id;
  final String type;   // 'Blood Pressure', 'Blood Sugar', etc.
  final String value;  // e.g. '120/80' for BP
  final String unit;
  final DateTime timestamp;
  final String? memberId; // null = self
  final String? notes;

  VitalEntry({
    String? id,
    required this.type,
    required this.value,
    required this.unit,
    DateTime? timestamp,
    this.memberId,
    this.notes,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'value': value,
        'unit': unit,
        'timestamp': timestamp.toIso8601String(),
        'memberId': memberId,
        'notes': notes,
      };

  factory VitalEntry.fromJson(Map<String, dynamic> json) => VitalEntry(
        id: json['id'],
        type: json['type'],
        value: json['value'],
        unit: json['unit'],
        timestamp: DateTime.parse(json['timestamp']),
        memberId: json['memberId'],
        notes: json['notes'],
      );
}
