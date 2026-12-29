# CampusConnect — College Lost & Found

CampusConnect is a Flutter app for students to report lost belongings and
return found items to their owners. It uses Supabase Authentication, Postgres,
and private Supabase Storage for accounts, reports, and photos.

## Features

- Splash screen and student email/password registration and sign-in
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
- A Supabase project

## Supabase setup

1. Create a Supabase project at [supabase.com/dashboard](https://supabase.com/dashboard).
2. In the project dashboard, open **SQL Editor**, paste the contents of
   [`supabase/setup.sql`](supabase/setup.sql), and run it. This creates the
   profile and report tables, row-level security policies, a private image
   bucket, and enables report change notifications.
3. In **Project Settings → API**, copy the **Project URL** and **publishable
   key**. A publishable key is intended for client apps; never use a secret or
   `service_role` key in the Flutter app.
4. Enable email/password sign-in in **Authentication → Sign In / Providers**.
   If email confirmation is enabled, users must confirm their address before
   signing in.
5. From PowerShell, run the app on a connected phone:

   ```powershell
   flutter devices
   flutter run -d YOUR_DEVICE_ID
   ```

   The project URL and Supabase publishable key are configured in `lib/main.dart`.
   The publishable key is intended for client apps; never put a secret or
   `service_role` key in the Flutter app.

The SQL setup script can be copied directly from
[`supabase/setup.sql`](supabase/setup.sql).

## Run on Android

```powershell
flutter doctor
flutter devices
```

Use the Supabase-configured `flutter run` command above to launch on a
USB-connected device.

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

The Firebase Firestore and Storage rules files are retained from an earlier
version and are not used by this app. Supabase access is controlled by the SQL
policies in `supabase/setup.sql`.
