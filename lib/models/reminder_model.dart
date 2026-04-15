import 'package:uuid/uuid.dart';

class MedicationReminder {
  final String id;
  final String medicationName;
  final String dosage;
  final String frequency;         // 'Once a day', 'Twice a day', etc.
  final List<String> times;       // e.g. ['08:00', '20:00']
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final String? notes;
  final String? memberId;

  MedicationReminder({
    String? id,
    required this.medicationName,
    required this.dosage,
    required this.frequency,
    required this.times,
    DateTime? startDate,
    this.endDate,
    this.isActive = true,
    this.notes,
    this.memberId,
  })  : id = id ?? const Uuid().v4(),
        startDate = startDate ?? DateTime.now();

  MedicationReminder copyWith({
    String? medicationName,
    String? dosage,
    String? frequency,
    List<String>? times,
    DateTime? startDate,
    DateTime? endDate,
    bool? isActive,
    String? notes,
    String? memberId,
  }) {
    return MedicationReminder(
      id: id,
      medicationName: medicationName ?? this.medicationName,
      dosage: dosage ?? this.dosage,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isActive: isActive ?? this.isActive,
      notes: notes ?? this.notes,
      memberId: memberId ?? this.memberId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'medicationName': medicationName,
        'dosage': dosage,
        'frequency': frequency,
        'times': times,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'isActive': isActive,
        'notes': notes,
        'memberId': memberId,
      };

  factory MedicationReminder.fromJson(Map<String, dynamic> json) =>
      MedicationReminder(
        id: json['id'],
        medicationName: json['medicationName'],
        dosage: json['dosage'],
        frequency: json['frequency'],
        times: List<String>.from(json['times']),
        startDate: DateTime.parse(json['startDate']),
        endDate: json['endDate'] != null ? DateTime.parse(json['endDate']) : null,
        isActive: json['isActive'] ?? true,
        notes: json['notes'],
        memberId: json['memberId'],
      );
}
