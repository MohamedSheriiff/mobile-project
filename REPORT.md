# CampusLoop — Technical Project Report

**Course:** Mobile Programming (Flutter & Dart)  
**Institution:** Alexandria National University, Faculty of Computer and Information  
**Prepared:** 23 December 2026  
**Project concept:** CampusLoop, a student event discovery and community app

## 1. Overview and implemented scope

CampusLoop helps students find campus activities, publish events, bookmark opportunities, and ask event-related questions. It is designed as a multi-screen Flutter application with Firebase Authentication, Cloud Firestore, Firebase Storage upload support, Provider-based dependency injection, and a live REST Countries API card.

Included source features are account registration/sign-in/sign-out; event feed and category filters; event detail; event creation with date/category/location; saved events per user; a country snapshot from a live API; and an event-specific real-time chat. The chat is the optional advanced bonus. The bonus uses Firestore snapshot streams for live message delivery and strict per-user write checks in the included rules.

The upload service and storage security rules are present. The current create-event form does not expose an image picker, so media upload is an available service integration point and is not represented as a user-tested flow.

## 2. Application flow and navigation

1. On launch, `main.dart` initializes Firebase and listens to the authentication state.
2. Signed-out users see the sign-in/register screen. Successful authentication opens the home screen.
3. Explore shows the live event stream and filters. A country card calls the external API and offers Retry if the request fails.
4. Tapping an event opens its detail screen and real-time chat. The user can send a message while signed in.
5. The bookmark action writes to that user's saved-event collection. The Saved navigation tab displays those events.
6. The add action opens the create-event form, validates fields, and writes an event document.

## 3. Architecture

The app uses a small service-oriented structure. Screens depend on injected service objects, models own JSON/Firestore conversion, and reusable UI lives in widgets. Provider supplies Firebase services and the typed API client. Firebase Auth's auth-state stream controls the app's signed-in route.

```text
lib/
  main.dart
  models/       country.dart, campus_event.dart
  services/     country_api.dart, firebase_service.dart
  screens/      auth_screen.dart, home_screen.dart,
                create_event_screen.dart, event_screen.dart
  widgets/      event_card.dart
test/           country_test.dart
```

## 4. Key logic

- `Country.fromJson` converts dynamic API JSON to a typed `Country`, with safe defaults for missing optional fields.
- `CountryApi.fetchEgypt` uses a real HTTPS request, an eight-second timeout, status validation, and empty/invalid-response checks. `HomeScreen` presents loading, error, and retry states.
- `FirebaseService` centralizes Authentication, Firestore event/saved/chat operations, and Storage uploads.
- Event and chat lists use Firestore snapshot streams so updates render as data changes.
- The forms validate user input before issuing Firebase writes. UI catches failures and gives a message rather than silently failing.
- Firestore and Storage rules limit writes to authenticated users and enforce event ownership, message authorship, image content type, and a 5 MB upload cap.

## 5. Testing plan and results

| Area | Verification | Result in this workspace |
|---|---|---|
| Country JSON model | Unit tests for full and partial API payloads | Tests authored, execution pending Flutter SDK |
| API success | Load country card on network | Requires Flutter run and network access |
| API timeout/offline/empty/error response | Confirm error card and Retry path | Handling implemented, runtime verification pending |
| Authentication | Register, sign in, invalid password, sign out | Requires Firebase project configuration |
| Events | Read feed, filter, create, empty feed, save/unsave | Requires Firestore configuration and test account |
| Chat bonus | Send/receive messages on two signed-in clients; deny unauthenticated writes | Requires Firebase configuration and two clients |
| Storage rules | Accept owned image under 5 MB, reject oversized/non-image/other user's path | Rules authored, emulator or Firebase test pending |
| Responsive layouts | Test narrow phone and larger device, keyboard and long text | Responsive constraints and scrolling used, visual verification pending |

No runtime test or APK build is claimed. Flutter and Dart are not installed in the available environment, and no Firebase project credentials/configuration were supplied. The Firebase integration is implemented in source but needs a project-specific generated `firebase_options.dart`, Android config, and live verification. Do not submit the test table as completed evidence until those checks have been run.

## 6. Deployment and security notes

The repository intentionally excludes Firebase configuration and signing secrets. Configure Firebase in the team's own project, deploy the included rules, enable App Check before production, and test rules in the Firebase Emulator Suite. For public event browsing, the current rules require authentication. Production deployments should also add moderation/reporting, pagination, input rate limits, and message retention policies.

## 7. Five-minute demo outline

- 0:00–0:40 — Explain the student event discovery problem and sign in.
- 0:40–1:30 — Show live event feed, category filtering, and API country card.
- 1:30–2:15 — Open an event and save it, then show the Saved tab.
- 2:15–3:05 — Create a new event and show the Firestore stream update.
- 3:05–4:10 — Open event chat and send a message from a second signed-in client.
- 4:10–5:00 — Demonstrate offline/API retry and briefly explain Firebase ownership rules.

For the offline portion, disable network briefly or use the emulator network controls. Present only behavior actually verified on the configured build.
