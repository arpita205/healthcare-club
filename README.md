# Healthcare Club 🏥

A **family-centric health management app** built with Flutter — 100% free tech stack, zero cloud costs.

## Features

- 🔐 **MPIN Authentication** — Secure 4-digit PIN login with shake animation
- 🚨 **Emergency Contacts** — One-tap WhatsApp & call with quick-dial banner
- 📋 **Health Records** — Upload prescriptions & lab reports (camera/gallery/PDF)
- 💊 **Medication Reminders** — Schedule once/twice/thrice daily with time pickers
- ❤️ **Health Vitals** — Log BP, Blood Sugar, Temperature, Weight, SpO2
- 🗺️ **Nearby Healthcare** — Free OpenStreetMap (no API key needed!)
- 👨‍👩‍👧 **Family Members** — Manage health profiles for the whole family
- 👤 **Profile** — Blood group, health stats, edit profile

## Tech Stack (100% Free)

| Layer | Technology |
|-------|-----------|
| Framework | Flutter (iOS + Android) |
| State | Provider (ChangeNotifier) |
| Storage | SharedPreferences (local) |
| Maps | flutter_map + OpenStreetMap |
| Fonts | Google Fonts (Poppins) |
| Auth | MPIN + local_auth (biometric) |
| Notifications | flutter_local_notifications |

## Getting Started

### Prerequisites
- Flutter SDK 3.x+
- Android Studio / Xcode
- Android emulator or physical device

### Run the App

```bash
# Clone the repo
git clone https://github.com/arpita205/healthcare-club.git
cd healthcare-club

# Install dependencies
flutter pub get

# Run on connected device/emulator
flutter run
```

## Project Structure

```
lib/
├── main.dart
├── core/             # Theme, colors, constants
├── models/           # 6 data models with JSON serialization
├── providers/        # AppProvider (ChangeNotifier)
├── services/         # StorageService (SharedPreferences)
└── features/
    ├── auth/         # Splash, MPIN Setup, MPIN Login
    ├── home/         # Dashboard, Main Shell
    ├── emergency/    # Emergency Contacts
    ├── records/      # Prescriptions & Lab Reports
    ├── vitals/       # Health Vitals
    ├── reminders/    # Medication Reminders
    ├── nearby/       # Nearby Healthcare Map
    ├── family/       # Family Members
    ├── notifications/# Notifications
    └── profile/      # User Profile
```

## Roadmap

- [ ] Biometric (fingerprint/face) unlock
- [ ] Real push notification scheduling
- [ ] Vitals charts with fl_chart
- [ ] Live GPS for nearby places
- [ ] App icon & native splash screen
- [ ] iOS permissions setup

## License

MIT License — free to use and modify.
