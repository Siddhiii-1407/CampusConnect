# CampusConnect — College Lost & Found

CampusConnect is an offline Flutter Android demo for students to report lost
belongings and return found items to their owners. It does not require a
Firebase project or internet connection.

## Features

- Splash screen and local demo registration and sign-in
- Student profile with name, email, and college
- Campus dashboard with live lost/found totals and recent reports
- Create and edit Lost or Found reports, including category, location, date,
  contact details, description, and an optional photo
- Browse live reports with text, type, and category filters
- View item details and contact information
- Manage and delete your own reports
- Material 3 layout that adapts to narrow and wide Android screens

## Requirements

- Flutter 3.47 or later (Dart 3.13 or later)
- Android Studio with Android SDK and an emulator, or a USB-debugging Android
  device
- Accounts, profiles, and reports are held in memory and reset when the app
  closes. This build is for local demonstration only; it does not sync data
  between devices.

## Run on Android

```powershell
flutter doctor
flutter devices
flutter run
```

In Android Studio, open the project root (the folder containing `pubspec.yaml`),
wait for Gradle sync, select an Android emulator or connected device, and run
the Flutter configuration. The first run may take longer while Android
dependencies are downloaded.

## Build the release APK

```powershell
flutter build apk --release
```

The APK is written to
`build/app/outputs/flutter-apk/app-release.apk`.

## Project structure

```text
lib/
  main.dart
  models/
    item_report.dart
    student_profile.dart
  screens/
    auth_screen.dart
    main_shell.dart
    report_form_screen.dart
  services/
    auth_service.dart
    report_service.dart
  utils/
    report_formatters.dart
  widgets/
    report_card.dart
firestore.rules
storage.rules
pubspec.yaml
```

The Firestore and Storage rules are retained from the cloud-backed version and
are not used by this offline demo.
