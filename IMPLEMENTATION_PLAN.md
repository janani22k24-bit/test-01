# HabitHive — Implementation Plan

## 1. Goal
**HabitHive** is an offline-first social habit tracker where users join small accountability groups ("hives") to build daily habits together. Members log daily check-ins, view shared group streaks, send gentle nudges to members who fall behind, and review monthly analytics to see which habits stick and which need redesigning.

## 2. Screens & Bottom Navigation
**Bottom Navigation (4 items):**
1. **Today** (`TodayScreen`) — Daily habit check-in list with quick toggle, current streak badges, and today's completion ring.
2. **Hives** (`HivesScreen`) — Accountability groups showing member avatars, shared streaks, and one-tap gentle nudge actions for members who haven't checked in.
3. **Analytics** (`AnalyticsScreen`) — Monthly heatmap/completion rates per habit, highlighting "Sticking" vs. "Needs Redesign" habits.
4. **Profile** (`ProfileScreen`) — User profile, notification/nudge preferences, light/dark theme toggle, and local data export/reset.

**Secondary / Modal Screens:**
- **Create / Edit Habit Sheet** (`HabitFormSheet`) — Add or edit a habit (title, frequency, target days, hive assignment).
- **Hive Detail Screen** (`HiveDetailScreen`) — Detailed member-by-member streak breakdown and nudge history for a selected hive.
- **Create / Join Hive Dialog** (`HiveFormDialog`) — Create a new hive or join one via invite code (seeded locally with realistic demo hives).

## 3. Data Model & Local Persistence (Offline-First)
- **Storage:** `shared_preferences` (JSON-serialized state for fast, zero-native-build-issue persistence across Android & Web/Chrome) wrapped in a `LocalStorageService` repository.
- **Core Models (`lib/models/`):**
  - `Habit`: `id`, `title`, `description`, `hiveId`, `targetDaysPerWeek`, `createdAt`, `isArchived`
  - `CheckIn`: `id`, `habitId`, `memberId`, `dateKey` (`YYYY-MM-DD`), `completed`, `timestamp`
  - `Hive`: `id`, `name`, `description`, `inviteCode`, `memberIds`
  - `HiveMember`: `id`, `name`, `avatarInitials`, `isCurrentUser`, `lastNudgedAt`
  - `Nudge`: `id`, `hiveId`, `fromMemberId`, `toMemberId`, `message`, `sentAt`

## 4. Theme & Folder Structure (`lib/`)
- **Theme (`lib/theme/app_theme.dart`):** Material 3 with warm honey/amber primary (`#F59E0B`), deep charcoal/slate surfaces in dark mode, and soft cream/warm-white surfaces in light mode.
- **Folder Structure:**
  ```text
  lib/
    main.dart
    app.dart
    models/
      habit.dart
      checkin.dart
      hive.dart
      nudge.dart
    services/
      local_storage_service.dart
      seed_data.dart
    state/
      habit_hive_controller.dart
    theme/
      app_theme.dart
    screens/
      today_screen.dart
      hives_screen.dart
      hive_detail_screen.dart
      analytics_screen.dart
      profile_screen.dart
    widgets/
      habit_card.dart
      streak_badge.dart
      hive_member_row.dart
      monthly_heatmap.dart
      habit_form_sheet.dart
  ```

## 5. Milestones & Screenshots

| Milestone | Delivers | Screenshot |
| :--- | :--- | :--- |
| **M1** | App shell, Material 3 light/dark theme, 4-tab bottom navigation, data models & seeded local storage | `assets/screenshots/01-today-shell.png` |
| **M2** | Today screen: daily habit check-ins, streak calculation, completion progress ring, add/edit habit sheet | `assets/screenshots/02-today-checkins.png` |
| **M3** | Hives screen & Hive Detail: group list, shared member streaks, one-tap gentle nudges with cooldown | `assets/screenshots/03-hives-nudges.png` |
| **M4** | Analytics screen: monthly completion rates, 30-day heatmap, "Sticking" vs. "Needs Redesign" insights | `assets/screenshots/04-monthly-analytics.png` |
| **M5** | Profile screen: theme toggle, nudge preferences, create/join hive dialog, data reset | `assets/screenshots/05-profile-settings.png` |
| **M6** | Polish, edge-case handling, unit & widget tests, final `flutter analyze` & `flutter test` pass | `assets/screenshots/06-final-overview.png` |

## 6. Verification at Each Milestone
- `flutter analyze` (must pass with 0 errors)
- `flutter test` (unit tests for streak/analytics logic + widget smoke tests)
- Chrome visual check (`flutter run -d chrome --web-port=8080`) and screenshot capture

## 7. Risks / Open Questions
- **Tooling:** `flutter`, `adb`, and `python` are not currently in `PATH` on this machine; Flutter SDK will need to be available before Step 3/4 execution.
- **Social sync:** Since the app is offline-first, other hive members' check-ins and nudges are simulated locally with realistic seed data until a backend is added.
