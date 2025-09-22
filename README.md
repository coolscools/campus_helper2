# campus_helper

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
## Campus Helper — Developer Guide and Runbook

Welcome! This guide explains what each part of the app does, how the pieces fit together, and how to run it on Windows. It’s written in simple terms so you can confidently answer exam questions like “what does this function do?” or “why is this line here?”

---

## What this app does

- Lets a student sign up / log in
- Shows available classrooms, lets you search them
- Books a classroom for 1 hour and shows your bookings
- Stores everything locally using SQLite (sqflite)

---

## Big-picture architecture

- UI (screens + widgets): under `lib/screens` and `lib/widgets`
- Data access: `lib/helpers/database_helper.dart` (SQLite CRUD)
- Models (data shapes): `lib/models/*.dart`
- Entry point: `lib/main.dart`

Data flow (high-level):

```text
User → Screen (UI) → DatabaseHelper → SQLite (local DB)
                                    ↑             ↓
                                 Models ← Maps from DB
```

Navigation flow:

```text
Splash → Login ↘︎ Home (tabs)
                                ├─ Classrooms (list)
                                ├─ Search
                                ├─ My Bookings
                                ├─ Profile
                                └─ Settings
```

Booking sequence (happy path):

```text
ClassroomDetails → [Book]
  1) insertBooking(user_id, classroom_id, now, now+1h)
  2) updateClassroomStatus(classroom.id, 'occupied')
  3) Navigate → BookingConfirmation
```

---

## File-by-file responsibilities and key functions

### lib/main.dart

- `main()`
  - Starts the app: `runApp(const CampusHelperApp())`.
- `class CampusHelperApp extends StatelessWidget`
  - Builds the MaterialApp: title, theme, hides debug banner.
  - `home: const SplashScreen()` is the first screen shown.

Why: A clean single entry point that sets global theme and the starting route.

---

### lib/helpers/database_helper.dart (The database manager)

Concepts:
- Singleton pattern: ensures only one database connection.
  - `static final DatabaseHelper _instance = DatabaseHelper._internal();`
  - `factory DatabaseHelper() => _instance;`
- Lazy DB open: caches a single `Database` instance in `_database`.

Key methods (what/why):
- `Future<Database> get database`
  - Returns an open database; opens it if needed.
- `_initDatabase()`
  - Builds a proper file path using `getDatabasesPath()` and `join(...)`.
  - Calls `openDatabase` with version and `onCreate` hook.
- `_createDatabase(db, version)`
  - Creates tables: `users`, `classrooms`, `bookings` with foreign keys.
  - Calls `_insertSampleData` to seed demo rows.
- `_insertSampleData(db)`
  - Inserts one demo user and three classrooms.

CRUD-like helpers used by the UI:
- `insertUser(Map user)` → adds a user row.
- `getUser(email, password)` → returns matching user (Map) or null; used by Login.
- `getAllClassrooms()` → list of all classrooms.
- `searchClassrooms(query)` → LIKE query on room_number/building.
- `updateClassroomStatus(id, status)` → marks room available/occupied.
- `insertBooking(Map booking)` → creates a booking.
- `getUserBookings(userId)` → returns joined booking + classroom info for display.

Why parameterized queries (`whereArgs`): prevent SQL injection and handle values safely.

---

### lib/models/*.dart (Data shapes)

- `user.dart`: User(id?, name, email, password) with `fromMap`/`toMap`.
- `classroom.dart`: Classroom(id, roomNumber, building, capacity, amenities?, status) with mapping to/from DB keys (snake_case ↔ camelCase).
- `booking.dart`: Booking(id, userId, classroomId, startTime, endTime, purpose?, status) with `fromMap`/`toMap`.

Why: Keeps DB maps out of UI code; easier to change later.

---

### lib/screens/splash_screen.dart

- Shows logo and app name; waits 3 seconds, then `pushReplacement` to Login.
- Reason for `pushReplacement`: prevent navigating back to splash.

### lib/screens/login_screen.dart

State:
- Form + TextEditingControllers, `DatabaseHelper`, loading flag.

Core function:
- `_login()`
	- Validates fields.
	- Calls `getUser(email, password)`.
	- On success: `Navigator.pushReplacement` to `HomeScreen(user: userMap)`.
	- On failure: shows red SnackBar.

Also offers “Demo Login” info to use seeded credentials.

### lib/screens/signup_screen.dart

Core function:
- `_signup()`
	- Validates name/email/password.
	- Calls `insertUser({...})` and shows green success SnackBar.
	- `Navigator.pop()` back to Login.

### lib/screens/home_screen.dart

State:
- `_selectedIndex` for bottom navigation.
- `classrooms` loaded from DB; `_isLoading` spinner.

Core functions:
- `_loadClassrooms()` → `getAllClassrooms()`; maps to `Classroom` model.
- `_onItemTapped(index)` → switch tabs.
- `_handleLogout()` → navigate back to Login and clear stack.
- `_buildClassroomsList()` → spinner/empty/list; on tap opens details and refreshes on return.

Tabs:
- Classrooms, Search, My Bookings, Profile, Settings.

### lib/screens/classroom_details_screen.dart

Core function:
- `_bookClassroom(context)`
	- Creates a 1-hour booking starting now.
	- `insertBooking` → `updateClassroomStatus('occupied')`.
	- `pushReplacement` to `BookingConfirmationScreen`.

UI shows room info and a Book button if available.

### lib/screens/booking_confirmation_screen.dart

UI-only screen showing success, room/building details, and buttons to go back to the first route (home).

### lib/screens/my_bookings_screen.dart

State:
- Loads user bookings (`getUserBookings`) and shows spinner/empty/list.

Helpers:
- `_formatDateTime(String)` uses `intl` to display readable times.

### lib/screens/profile_screen.dart

Shows the logged-in user’s name/email/id with some placeholder stats.

### lib/screens/settings_screen.dart

Contains toggles (placeholders), Help/About/Feedback dialogs, and Logout confirmation that calls `onLogout()`.

---

### lib/widgets (Reusable UI)

- `classroom_card.dart`: Ready-made list tile for a `Classroom` (status color, capacity, amenities, tap handler).
- `booking_card.dart`: Ready-made card for a booking (room/building, formatted start/end, status chip).

Why: DRY, consistent UI components if reused across screens.

---

## Visuals (ASCII)

App layer diagram:

```text
┌───────────────┐       ┌────────────────────┐       ┌───────────┐
│   Screens     │  →    │  DatabaseHelper    │  →    │  SQLite   │
│ (UI Widgets)  │       │ (CRUD + Seeding)   │       │  Tables   │
└───────────────┘       └────────────────────┘       └───────────┘
         ↑                         ↓                         ↑
         └──────────── Models (toMap/fromMap) ───────────────┘
```

Navigation flow:

```text
Splash
  ↓ (3s)
Login ──────→ Signup (optional)
  ↓ success
Home ─ Tabs: [Classrooms, Search, My Bookings, Profile, Settings]
```

Booking flow:

```text
Home list → Classroom Details → [Book]
  ├─ insertBooking(user_id, classroom_id, now, now+1h)
  ├─ updateClassroomStatus(..., 'occupied')
  └─ pushReplacement → Booking Confirmation
```

---

## How to run (Windows, PowerShell)

Prerequisites:
- Flutter SDK installed and in PATH (`flutter --version` should work)
- Android Studio and an emulator, or a real Android device with USB debugging

1) Install dependencies
```powershell
flutter pub get
```

2) Check a device/emulator is available
```powershell
flutter devices
```

3) Run the app
```powershell
flutter run
```

Optional (tests):
- If the default test references `MyApp`, update it to `CampusHelperApp()` in `test/widget_test.dart`.
```powershell
flutter test
```

Troubleshooting:
- Gradle build file quotes (Android):
  - Ensure any Gradle classpath lines are correctly quoted. Example:
    `classpath 'com.google.dagger:hilt-android-gradle-plugin:2.48'`
- SDK compatibility:
  - `pubspec.yaml` uses `sdk: '>=3.0.0 <4.0.0'`. Make sure your Flutter/Dart SDK matches.
- Database seeding:
  - If schema changes and you need a clean DB, uninstall the app or bump the DB `version` in `openDatabase` to trigger `onCreate`/migrations.

---

## Quick Q&A for viva/exam

- Why a singleton `DatabaseHelper`?
  - To avoid opening multiple database connections and to reuse the same instance efficiently.

- Why parameterized queries (`whereArgs`)?
  - Security and correctness: avoids SQL injection and handles special characters safely.

- Why `pushReplacement` from Splash/Login?
  - Prevents navigating back to splash/login after entering the app.

- What does `toMap`/`fromMap` do in models?
  - Converts between database rows (Map) and Dart objects; keeps UI clean.

- Why `intl` is used?
  - For user-friendly date/time formatting of bookings.

---

## What to say for key functions

- `DatabaseHelper.getUser(email, password)`: Looks up a user with matching credentials and returns their row if found; used in login.
- `DatabaseHelper.insertUser(map)`: Saves a new user; used in signup.
- `DatabaseHelper.getAllClassrooms()`: Fetches all rooms for the home list.
- `DatabaseHelper.searchClassrooms(query)`: Filters classrooms by room number or building.
- `DatabaseHelper.insertBooking(map)`: Saves a booking with times and purpose.
- `DatabaseHelper.updateClassroomStatus(id, 'occupied'|'available')`: Reflects booking state on the room.
- `DatabaseHelper.getUserBookings(userId)`: Gets bookings joined with room details for display in “My Bookings”.

UI highlights:
- `LoginScreen._login()`: Validates inputs, hits DB, navigates on success.
- `SignupScreen._signup()`: Writes new user, pops back to login.
- `HomeScreen._loadClassrooms()`: Loads and maps data to models; shows spinner/errors.
- `ClassroomDetailsScreen._bookClassroom()`: Writes booking + updates status + confirms.
- `MyBookingsScreen._loadBookings()`: Loads joined data and formats dates.

---

You’re ready! Skim this once before your exam/demo. If you want an even shorter one-page cheatsheet, I can generate that too.
