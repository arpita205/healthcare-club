import 'package:uuid/uuid.dart';

class HealthRecord {
  final String id;
  final String type;       // 'prescription' | 'lab_report'
  final String? title;
  final String? doctorName;
  final String? hospitalName;
  final String filePath;   // local path
  final String fileType;   // 'image' | 'pdf'
  final DateTime date;
  final String? memberId;
  final String? notes;

  HealthRecord({
    String? id,
    required this.type,
    this.title,
    this.doctorName,
    this.hospitalName,
    required this.filePath,
    required this.fileType,
    DateTime? date,
    this.memberId,
    this.notes,
  })  : id = id ?? const Uuid().v4(),
        date = date ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'doctorName': doctorName,
        'hospitalName': hospitalName,
        'filePath': filePath,
        'fileType': fileType,
        'date': date.toIso8601String(),
        'memberId': memberId,
        'notes': notes,
      };

  factory HealthRecord.fromJson(Map<String, dynamic> json) => HealthRecord(
        id: json['id'],
        type: json['type'],
        title: json['title'],
        doctorName: json['doctorName'],
        hospitalName: json['hospitalName'],
        filePath: json['filePath'],
        fileType: json['fileType'],
        date: DateTime.parse(json['date']),
        memberId: json['memberId'],
        notes: json['notes'],
      );
}
