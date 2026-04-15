import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/emergency_contact_model.dart';
import '../models/vital_model.dart';
import '../models/record_model.dart';
import '../models/reminder_model.dart';
import '../models/family_member_model.dart';
import '../models/user_model.dart';
import '../core/utils/app_constants.dart';

class StorageService {
  static StorageService? _instance;
  static StorageService get instance => _instance ??= StorageService._();
  StorageService._();

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // ── USER ──────────────────────────────────────────────────────────────────

  Future<void> saveUser(UserModel user) async {
    await _prefs.setString('user_data', jsonEncode(user.toJson()));
    await _prefs.setString(AppConstants.keyUserId, user.id);
    await _prefs.setString(AppConstants.keyUserName, user.name);
    await _prefs.setString(AppConstants.keyUserPhone, user.phone);
    if (user.bloodGroup != null) {
      await _prefs.setString(AppConstants.keyUserBloodGroup, user.bloodGroup!);
    }
    await _prefs.setBool(AppConstants.keyIsLoggedIn, true);
  }

  UserModel? getUser() {
    final data = _prefs.getString('user_data');
    if (data == null) return null;
    return UserModel.fromJson(jsonDecode(data));
  }

  Future<void> updateUser(UserModel user) => saveUser(user);

  bool get isLoggedIn => _prefs.getBool(AppConstants.keyIsLoggedIn) ?? false;

  String get userName => _prefs.getString(AppConstants.keyUserName) ?? 'User';

  Future<void> setLoggedIn(bool value) async {
    await _prefs.setBool(AppConstants.keyIsLoggedIn, value);
  }

  // ── MPIN ──────────────────────────────────────────────────────────────────

  Future<void> saveMpin(String mpin) async {
    await _prefs.setString(AppConstants.keyMpin, mpin);
  }

  String? getMpin() => _prefs.getString(AppConstants.keyMpin);

  bool get hasMpin => _prefs.getString(AppConstants.keyMpin) != null;

  // ── EMERGENCY CONTACTS ────────────────────────────────────────────────────

  List<EmergencyContact> getEmergencyContacts() {
    final data = _prefs.getString('emergency_contacts');
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((e) => EmergencyContact.fromJson(e)).toList();
  }

  Future<void> saveEmergencyContacts(List<EmergencyContact> contacts) async {
    await _prefs.setString(
      'emergency_contacts',
      jsonEncode(contacts.map((c) => c.toJson()).toList()),
    );
  }

  Future<void> addEmergencyContact(EmergencyContact contact) async {
    final contacts = getEmergencyContacts();
    contacts.add(contact);
    await saveEmergencyContacts(contacts);
  }

  Future<void> deleteEmergencyContact(String id) async {
    final contacts = getEmergencyContacts();
    contacts.removeWhere((c) => c.id == id);
    await saveEmergencyContacts(contacts);
  }

  // ── HEALTH RECORDS ────────────────────────────────────────────────────────

  List<HealthRecord> getRecords({String? type}) {
    final data = _prefs.getString('health_records');
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    final records = list.map((e) => HealthRecord.fromJson(e)).toList();
    if (type != null) return records.where((r) => r.type == type).toList();
    return records;
  }

  Future<void> saveRecords(List<HealthRecord> records) async {
    await _prefs.setString(
      'health_records',
      jsonEncode(records.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> addRecord(HealthRecord record) async {
    final records = getRecords();
    records.insert(0, record);
    await saveRecords(records);
  }

  Future<void> deleteRecord(String id) async {
    final records = getRecords();
    records.removeWhere((r) => r.id == id);
    await saveRecords(records);
  }

  // ── HEALTH VITALS ─────────────────────────────────────────────────────────

  List<VitalEntry> getVitals({String? type}) {
    final data = _prefs.getString('health_vitals');
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    final vitals = list.map((e) => VitalEntry.fromJson(e)).toList();
    if (type != null) return vitals.where((v) => v.type == type).toList();
    return vitals;
  }

  Future<void> saveVitals(List<VitalEntry> vitals) async {
    await _prefs.setString(
      'health_vitals',
      jsonEncode(vitals.map((v) => v.toJson()).toList()),
    );
  }

  Future<void> addVital(VitalEntry vital) async {
    final vitals = getVitals();
    vitals.insert(0, vital);
    await saveVitals(vitals);
  }

  // ── REMINDERS ─────────────────────────────────────────────────────────────

  List<MedicationReminder> getReminders() {
    final data = _prefs.getString('reminders');
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((e) => MedicationReminder.fromJson(e)).toList();
  }

  Future<void> saveReminders(List<MedicationReminder> reminders) async {
    await _prefs.setString(
      'reminders',
      jsonEncode(reminders.map((r) => r.toJson()).toList()),
    );
  }

  Future<void> addReminder(MedicationReminder reminder) async {
    final reminders = getReminders();
    reminders.insert(0, reminder);
    await saveReminders(reminders);
  }

  Future<void> deleteReminder(String id) async {
    final reminders = getReminders();
    reminders.removeWhere((r) => r.id == id);
    await saveReminders(reminders);
  }

  Future<void> toggleReminder(String id) async {
    final reminders = getReminders();
    final index = reminders.indexWhere((r) => r.id == id);
    if (index != -1) {
      reminders[index] = reminders[index].copyWith(
        isActive: !reminders[index].isActive,
      );
      await saveReminders(reminders);
    }
  }

  // ── FAMILY MEMBERS ────────────────────────────────────────────────────────

  List<FamilyMember> getFamilyMembers() {
    final data = _prefs.getString('family_members');
    if (data == null) return [];
    final List<dynamic> list = jsonDecode(data);
    return list.map((e) => FamilyMember.fromJson(e)).toList();
  }

  Future<void> saveFamilyMembers(List<FamilyMember> members) async {
    await _prefs.setString(
      'family_members',
      jsonEncode(members.map((m) => m.toJson()).toList()),
    );
  }

  Future<void> addFamilyMember(FamilyMember member) async {
    final members = getFamilyMembers();
    members.add(member);
    await saveFamilyMembers(members);
  }

  Future<void> deleteFamilyMember(String id) async {
    final members = getFamilyMembers();
    members.removeWhere((m) => m.id == id);
    await saveFamilyMembers(members);
  }

  // ── NOTIFICATIONS ─────────────────────────────────────────────────────────

  List<Map<String, dynamic>> getNotifications() {
    final data = _prefs.getString('notifications');
    if (data == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(data));
  }

  Future<void> addNotification(Map<String, dynamic> notification) async {
    final notifications = getNotifications();
    notifications.insert(0, notification);
    if (notifications.length > 50) notifications.removeLast();
    await _prefs.setString('notifications', jsonEncode(notifications));
  }

  Future<void> clearNotifications() async {
    await _prefs.remove('notifications');
  }

  // ── CLEAR ALL ─────────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
