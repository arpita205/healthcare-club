// App-wide constants
class AppConstants {
  // App Info
  static const String appName = 'Healthcare Club';
  static const String appTagline = 'Stay Healthy, Stay Safe';

  // Storage Keys
  static const String keyMpin = 'user_mpin';
  static const String keyUserName = 'user_name';
  static const String keyUserPhone = 'user_phone';
  static const String keyUserBloodGroup = 'user_blood_group';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserId = 'user_id';

  // Blood Groups
  static const List<String> bloodGroups = [
    'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'
  ];

  // Relation Types (Emergency / Family)
  static const List<String> emergencyRelations = [
    'Father', 'Mother', 'Spouse', 'Son', 'Daughter',
    'Brother', 'Sister', 'Friend', 'Doctor', 'Other'
  ];

  static const List<String> familyRelations = [
    'Father', 'Mother', 'Spouse', 'Son', 'Daughter',
    'Brother', 'Sister', 'Grandfather', 'Grandmother', 'Other'
  ];

  // Vital Types
  static const String vitalBloodPressure = 'Blood Pressure';
  static const String vitalBloodSugar = 'Blood Sugar';
  static const String vitalTemperature = 'Temperature';
  static const String vitalWeight = 'Weight';
  static const String vitalSpO2 = 'SpO2';

  // Vital Units
  static const Map<String, String> vitalUnits = {
    'Blood Pressure': 'mmHg',
    'Blood Sugar': 'mg/dL',
    'Temperature': '°F',
    'Weight': 'kg',
    'SpO2': '%',
  };

  // Record Types
  static const String recordPrescription = 'prescription';
  static const String recordLabReport = 'lab_report';

  // Reminder Frequency
  static const String freqOnce = 'Once a day';
  static const String freqTwice = 'Twice a day';
  static const String freqThrice = 'Thrice a day';
  static const String freqCustom = 'Custom';

  // Nearby Types
  static const String nearbyHospital = 'hospital';
  static const String nearbyPharmacy = 'pharmacy';
  static const String nearbyLab = 'diagnostic lab';
  static const String nearbyClinic = 'clinic';
}
