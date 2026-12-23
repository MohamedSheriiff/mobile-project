# CampusLoop

CampusLoop is a Flutter student event discovery and campus community app backed by Firebase Authentication, Cloud Firestore, Firebase Storage, and the public World Bank API for live Egypt population data.

## Features

- **Firebase Authentication**: Register with name/email/password, sign in, sign out, session persistence via `userChanges()`, inline validation, password visibility toggle, and user-friendly error messages.
- **Live Egypt Country Snapshot**: Displays Egypt, Cairo, Africa, Egypt's flag (`flagcdn.com/w160/eg.png`), and real total population fetched from the public **World Bank API** (`https://api.worldbank.org/v2/country/EGY/indicator/SP.POP.TOTL?format=json&mrnev=1`) with no API key required, strict country verification (`EGY`/`EG`), timeout, offline/error states, and manual retry/refresh.
- **Explore Events**: Real-time Cloud Firestore event stream sorted by start date/time, category filter chips (`All`, `Workshop`, `Social`, `Career`, `Wellbeing`), context-aware empty states, pull-to-refresh, and live saved-state icons persisted in Firestore.
- **Create & Edit Events**: Full form with title, description, category, campus location, date **and** time pickers, optional cover image upload via `image_picker` and Firebase Storage (with 5 MB validation and live upload progress bar), plus owner-only edit and delete actions.
- **Event Details & Real-Time Chat**: Tabbed `Details` and `Chat` layout for clean usability across Android screen sizes and keyboards, live event updates, save/unsave toggle in the app bar, real-time Firestore chat with sender names, ownership styling, timestamps, auto-scroll, and owner-only message deletion.
- **Saved Events**: Real-time per-user saved list stored at `users/{uid}/saved/{eventId}`, persisted across logout/login, and safely filtering out missing or deleted events.

## Project Structure

```text
lib/
  main.dart                    # Firebase init, Provider DI, Material 3 theme
  firebase_options.dart        # FlutterFire configuration (campusloop-a0190)
  models/
    campus_event.dart          # Strongly typed CampusEvent model & categories
    country.dart               # World Bank Egypt parser & validator
  services/
    country_api.dart           # Public World Bank API client with error handling
    firebase_service.dart      # Auth, Firestore, Storage & error message helpers
  screens/
    auth_screen.dart           # Sign-in and registration screen
    home_screen.dart           # Explore & Saved tabs + live Egypt snapshot card
    create_event_screen.dart   # Create/edit event form + optional image upload
    event_screen.dart          # Event details & real-time event chat tabs
  widgets/
    event_card.dart            # Reusable event card widget
test/
  country_test.dart            # World Bank API & validation unit tests
  campus_event_test.dart       # Model parsing & Firebase error mapping tests
  widget_test.dart             # AuthScreen & EventCard widget tests
firestore.rules                # Cloud Firestore security rules
storage.rules                  # Firebase Storage security rules
```

## Prerequisites

- Flutter SDK (3.x stable) and Dart
- Android Studio / Android SDK (for Android emulator or APK builds)
- Firebase project (`campusloop-a0190` is currently configured via `android/app/google-services.json` and `lib/firebase_options.dart`)

## Setup & Run

1. Install packages:
   ```bash
   flutter pub get
   ```
2. Verify code formatting, static analysis, and tests:
   ```bash
   dart format .
   flutter analyze
   flutter test
   ```
3. Run on a connected Android device or emulator:
   ```bash
   flutter run
   ```
4. Build APKs:
   ```bash
   flutter build apk --debug
   flutter build apk --release
   ```
   *(Note: The release build in `android/app/build.gradle.kts` currently uses the debug signing configuration for testing. Configure a real release keystore before publishing to Google Play.)*

## Firebase Console Configuration (Manual Steps)

To ensure all cloud features work on your Firebase project (`campusloop-a0190`):

1. **Authentication**: Enable **Build → Authentication → Sign-in method → Email/Password**.
2. **Cloud Firestore**: Ensure a Firestore database is created in **Build → Firestore Database**.
3. **Firebase Storage**: Enable **Build → Storage** (required for optional event cover image uploads). Note that Storage setup may require a billing-enabled plan depending on your Firebase project tier.
4. **Deploy Security Rules**:
   - Either deploy via Firebase CLI:
     ```bash
     firebase deploy --only firestore:rules,storage
     ```
   - Or manually paste `firestore.rules` into **Firestore Database → Rules** and `storage.rules` into **Storage → Rules**, then click **Publish**.
5. **Re-registering for a different Firebase project (optional)**:
   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

## Security Rules Summary

- **Events (`/events/{eventId}`)**: Signed-in users can read events and create events with validated fields and `ownerId == request.auth.uid`. Only the event owner can update (without changing `ownerId`) or delete their event.
- **Event Chat (`/events/{eventId}/messages/{messageId}`)**: Signed-in users can read and post messages to existing events (`uid == request.auth.uid`, 1–1200 chars). Only the message author can edit or delete their message.
- **Saved Events (`/users/{uid}/saved/{eventId}`)**: Strictly private to the signed-in owner (`request.auth.uid == uid`).
- **Event Cover Images (`/event-covers/{uid}/{fileName}`)**: Authenticated read; only the matching user (`request.auth.uid == uid`) can upload/update valid image files (`jpeg`, `jpg`, `png`, `webp`) strictly under **5 MB**, or delete their own files.
- **Default Deny**: All other Firestore and Storage paths are explicitly denied.

## Notes on the Country API Fix

Previously, `CountryApi.fetchEgypt()` called the REST Countries v5 endpoint using the placeholder demo token `Authorization: Bearer rc_live_demo`. That demo endpoint ignores the requested country and always returns a sample payload for **Canada**.

It has been replaced with the keyless, official **World Bank API** (`api.worldbank.org`) for Egypt's total population (`SP.POP.TOTL`), with strict response verification ensuring the returned record has `countryiso3code == "EGY"`, `country.id == "EG"`, and `"egypt"` in the country name. No API key or demo token is used.
