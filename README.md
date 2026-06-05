	# Task Manager - Flutter (Intern Project)

A small Flutter task management app with:

- Splash screen
- Login and Sign Up (simple, stored in SharedPreferences for demo)
- Home screen showing tasks
- Add, delete, mark tasks complete
- Data persistence using `shared_preferences`

This repository contains a compact app suitable for learning navigation, state, and persistence.

## Setup

Requirements:

- Flutter SDK (>= 3.10)
- A connected device or emulator

Install dependencies and run:

```bash
flutter pub get
flutter run
```

## Usage

- When first running, create a new account using Sign Up.
- After signing up you'll be taken to the Home screen.
- Use the + button (app bar or FAB) to add new tasks.
- Tap the checkbox to mark tasks complete; use the delete icon or swipe to remove.
- Use the menu in the app bar to log out.

## Notes

- This sample stores usernames and passwords in plain text in `SharedPreferences` for demonstration only. Do NOT use this approach in production. Use proper authentication (Firebase Auth, OAuth, etc.) and secure storage for credentials.
- Tasks are stored per-user using keys in `SharedPreferences`.

## Project structure

- `lib/main.dart` — app entry point
- `lib/app.dart` — route setup and theme
- `lib/screens/` — splash, login, sign up, and home screens
- `lib/services/storage_service.dart` — SharedPreferences persistence helper
- `lib/models/task_item.dart` — task data model

If you want, I can also split the app bar/actions and form widgets into reusable components.

samples, guidance on mobile development, and a full API reference.
