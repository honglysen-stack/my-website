# Daymark

Daymark is a small study-routine and note-taking app built with Flutter. It uses
a dark charcoal interface with yellow highlights and does not use or represent
any third-party brand.

## Open and run

1. Install the Flutter SDK and the Android or iOS tooling required for your
   target device.
2. Open this project folder in VS Code. Install the Flutter and Dart extensions
   if prompted.
3. In the VS Code terminal, run:

   ```sh
   flutter pub get
   flutter run
   ```

   Choose a connected phone or start an Android/iOS emulator first.

## Demo login

The login is local-only and does not contact a server. Enter any valid-looking
email address and a password of at least four characters, then tap **Log In**.
You can also tap **Continue as guest** to skip the form.

## Features

- **Courses:** Add courses, open course details and create, edit or delete notes.
- **Schedule:** Review the sample daily routine with Time, Activity, Why It
  Matters and editable What to do action notes.
- **Goals:** Create weekly, monthly and yearly goals and mark them complete.
- **Plans:** Add dated and timed plans, including for tomorrow or future dates.
- **Reminders:** Add a title, date and time from any schedule activity or plan.
  Open the bell in the app bar to mark reminders complete or delete them.

## Local data and notifications

Courses, notes, goals, plans, schedule action notes and reminders are serialized
as JSON and stored on the device using `shared_preferences`. Data survives
restarts on that device; it is not synchronized or backed up to an account.
The first launch includes sample courses, a study schedule and a plan for
tomorrow. Deleting a course also deletes its notes.

Reminders are currently an in-app list and do **not** trigger operating-system
notifications. Local notification delivery can be added later with a plugin
such as `flutter_local_notifications`, including Android notification channel
and runtime permission setup, and iOS notification permission requests.

## Source layout

- `lib/main.dart` contains the data models and storage, login, navigation, and
  feature screens and dialogs.
- `test/widget_test.dart` checks demo login validation and the main app sections.
