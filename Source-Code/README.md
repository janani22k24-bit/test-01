# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
flutter pub get
flutter run -d chrome --web-hostname localhost --web-port 5173
flutter run            # Android device / emulator
flutter build apk --release
```

## HabitHive features

The app is an offline-first demo. It stores habits, check-ins, hives, activity
posts, and profile preferences on the current device. It includes habit goals
and per-habit reminder preferences, a calendar/history view, streak and weekly
analytics, hive invite codes and member controls, nudges, announcements,
celebrations, reactions, profile editing, data export, and theme settings.

Sign-in and registration are demo-only: credentials are not authenticated or
stored, password reset/change emails are not sent, and there is no server-side
account or social sync. Reminder times are saved as preferences but are not
scheduled as operating-system notifications. Hive members and activity are
device-local demo data.

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

