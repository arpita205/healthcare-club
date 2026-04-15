import 'package:flutter/foundation.dart';
import '../models/emergency_contact_model.dart';
import '../models/vital_model.dart';
import '../models/record_model.dart';
import '../models/reminder_model.dart';
import '../models/family_member_model.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AppProvider extends ChangeNotifier {
  final StorageService _storage = StorageService.instance;

  // ── State ──────────────────────────────────────────────────────────────────
  UserModel? _user;
  List<EmergencyContact> _emergencyContacts = [];
  List<HealthRecord> _records = [];
  List<VitalEntry> _vitals = [];
  List<MedicationReminder> _reminders = [];
  List<FamilyMember> _familyMembers = [];
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = false;

  // ── Getters ────────────────────────────────────────────────────────────────
  UserModel? get user => _user;
  List<EmergencyContact> get emergencyContacts => _emergencyContacts;
  List<HealthRecord> get records => _records;
  List<VitalEntry> get vitals => _vitals;
  List<MedicationReminder> get reminders => _reminders;
  List<FamilyMember> get familyMembers => _familyMembers;
  List<Map<String, dynamic>> get notifications => _notifications;
  bool get isLoading => _isLoading;

  List<HealthRecord> get prescriptions =>
      _records.where((r) => r.type == 'prescription').toList();
  List<HealthRecord> get labReports =>
      _records.where((r) => r.type == 'lab_report').toList();

  EmergencyContact? get primaryEmergencyContact =>
      _emergencyContacts.isNotEmpty ? _emergencyContacts.first : null;

  VitalEntry? latestVital(String type) {
    final ofType = _vitals.where((v) => v.type == type).toList();
    if (ofType.isEmpty) return null;
    ofType.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return ofType.first;
  }

  // ── Init ───────────────────────────────────────────────────────────────────
  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    _user = _storage.getUser();
    _emergencyContacts = _storage.getEmergencyContacts();
    _records = _storage.getRecords();
    _vitals = _storage.getVitals();
    _reminders = _storage.getReminders();
    _familyMembers = _storage.getFamilyMembers();
    _notifications = _storage.getNotifications();

    _isLoading = false;
    notifyListeners();
  }

  // ── User ───────────────────────────────────────────────────────────────────
  Future<void> saveUser(UserModel user) async {
    await _storage.saveUser(user);
    _user = user;
    notifyListeners();
  }

  Future<void> updateUser(UserModel user) async {
    await _storage.updateUser(user);
    _user = user;
    notifyListeners();
  }

  // ── Emergency Contacts ─────────────────────────────────────────────────────
  Future<void> addEmergencyContact(EmergencyContact contact) async {
    await _storage.addEmergencyContact(contact);
    _emergencyContacts = _storage.getEmergencyContacts();
    notifyListeners();
  }

  Future<void> deleteEmergencyContact(String id) async {
    await _storage.deleteEmergencyContact(id);
    _emergencyContacts = _storage.getEmergencyContacts();
    notifyListeners();
  }

  // ── Records ────────────────────────────────────────────────────────────────
  Future<void> addRecord(HealthRecord record) async {
    await _storage.addRecord(record);
    _records = _storage.getRecords();
    notifyListeners();
  }

  Future<void> deleteRecord(String id) async {
    await _storage.deleteRecord(id);
    _records = _storage.getRecords();
    notifyListeners();
  }

  // ── Vitals ─────────────────────────────────────────────────────────────────
  Future<void> addVital(VitalEntry vital) async {
    await _storage.addVital(vital);
    _vitals = _storage.getVitals();
    notifyListeners();
  }

  // ── Reminders ──────────────────────────────────────────────────────────────
  Future<void> addReminder(MedicationReminder reminder) async {
    await _storage.addReminder(reminder);
    _reminders = _storage.getReminders();
    notifyListeners();
  }

  Future<void> deleteReminder(String id) async {
    await _storage.deleteReminder(id);
    _reminders = _storage.getReminders();
    notifyListeners();
  }

  Future<void> toggleReminder(String id) async {
    await _storage.toggleReminder(id);
    _reminders = _storage.getReminders();
    notifyListeners();
  }

  // ── Family ─────────────────────────────────────────────────────────────────
  Future<void> addFamilyMember(FamilyMember member) async {
    await _storage.addFamilyMember(member);
    _familyMembers = _storage.getFamilyMembers();
    notifyListeners();
  }

  Future<void> deleteFamilyMember(String id) async {
    await _storage.deleteFamilyMember(id);
    _familyMembers = _storage.getFamilyMembers();
    notifyListeners();
  }

  // ── Notifications ──────────────────────────────────────────────────────────
  Future<void> addNotification(String title, String body) async {
    final n = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'title': title,
      'body': body,
      'timestamp': DateTime.now().toIso8601String(),
      'isRead': false,
    };
    await _storage.addNotification(n);
    _notifications = _storage.getNotifications();
    notifyListeners();
  }

  Future<void> clearNotifications() async {
    await _storage.clearNotifications();
    _notifications = [];
    notifyListeners();
  }

  // ── Logout ─────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    await _storage.setLoggedIn(false);
    _user = null;
    _emergencyContacts = [];
    _records = [];
    _vitals = [];
    _reminders = [];
    _familyMembers = [];
    _notifications = [];
    notifyListeners();
  }
}
