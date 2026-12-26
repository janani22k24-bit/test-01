# 🐝 HabitHive

**Build Better Habits Together.**

## Project Information
- **Developer:** Janani (`janani22k24-bit`)
- **Application Name:** HabitHive
- **Domain:** Personal Productivity & Social Habit Tracking
- **End Users:** Students, friends, and individuals who want to build consistent daily habits through small-group accountability.

## Overview & Outcomes
HabitHive is a social habit tracker where users join small accountability groups called **Hives** to build daily habits together. Members log daily check-ins, track personal and shared group streaks, send gentle nudges to members who fall behind, and review monthly analytics to see which habits stick and which need redesigning.

## Features
- **Authentication:** Sign In, Create Account, Forgot Password, and Continue with Google (account picker)
- **Home Dashboard:** Daily completion ring, Quick Stats (Pending, Hives, Today %), daily check-ins, and Notifications & Nudges center
- **My Habits:** Create, Edit, Delete, Pause/Restart habits, categories, and weekly targets
- **My Hives:** Create Hives, Join via Invite Code or one-tap public Hives, view member streaks, send gentle nudges, and Weekly Hive Challenge
- **Analytics:** 30-day consistency heatmap, Achievement Badges, and "Sticking" vs. "Needs Redesign" breakdown
- **Profile & Settings:** Logged-in user display, Dark Mode, 5-color Theme Picker, Daily Reminder Time, and Reset Demo Data

## Technology Used
- **Frontend:** Flutter, Dart, Material 3, `shared_preferences`
- **Backend:** Node.js, Express.js, CORS, dotenv (`Source-Code/Backend/`)
- **Build & Tooling:** Android SDK (`apk/HabitHive-1.0.0.apk`), Git & GitHub

## App Flow
```text
[ Launch HabitHive ]
        |
        v
[ Login / Register / Continue with Google ]
        |
        v
[ Main 5-Tab Navigation ]
   |         |           |           |            |
   v         v           v           v            v
[ Home ] [ My Habits ] [ My Hives ] [ Analytics ] [ Profile ]
   |         |           |           |            |
   v         v           v           v            v
Daily      Add/Edit/   Create/Join   30-Day       Dark Mode,
Check-ins  Pause/      by Code &     Heatmap &    Theme Color,
& Stats    Delete      Nudge         Badges       Reminders
```

## How to Run Locally
### Frontend (Flutter)
```powershell
cd Source-Code
flutter pub get
flutter run -d web-server
```

### Backend (Node.js + Express)
```powershell
cd Source-Code/Backend
npm install
npm start
```
Health check: `http://localhost:3000/api/v1/health`

### Android APK
Download and install `apk/HabitHive-1.0.0.apk` on any Android device.


Frontend: http://localhost:55347
Backend: http://localhost:3000/api/v1/health