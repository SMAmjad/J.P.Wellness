<div align="center">

<img src="assets/icons/app_icon.png" alt="JP Wellness logo" height="120">

# JP Wellness

**An on-demand mobile massage booking app that connects clients with vetted, admin-approved massage therapists.**

A Flutter + Firebase app with three roles (Client, Therapist and Admin), built end to end for a US-based wellness business.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.9+-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%7C%20Firestore%20%7C%20Crashlytics-FFCA28?logo=firebase&logoColor=black)
![GetX](https://img.shields.io/badge/State-GetX-8A2BE2)
![Platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS-3DDC84?logo=android&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

[Screenshots](#screenshots) · [Features](#features-by-role) · [How booking works](#how-a-booking-works) · [Architecture](#architecture) · [Run it locally](#getting-started)

</div>

---

## The problem

Booking a mobile massage usually means phone calls, back-and-forth messages and no clear picture of who is actually coming to your home or hotel. Therapists, on the other hand, juggle requests across several channels and have no single place to manage their schedule.

**JP Wellness puts the whole flow in one app.** Clients pick a massage type, date, time and location, and book a therapist who is verified, available and free at that time. Therapists accept, reschedule or complete sessions from their own dashboard, and an admin approves every therapist before clients can see them.

## Highlights

- **Three complete user roles.** Client, Therapist and Admin, each with its own home screen, backed by Firebase Authentication and Cloud Firestore.
- **Vetted therapists only.** Therapists register with their massage license and insurance photos. They stay hidden from clients until an admin reviews the documents and approves them.
- **Smart booking rules.** A booking is refused if it is in the past, outside the therapist's working days or hours (9 AM to 6 PM), or overlaps another pending or confirmed session of the same therapist.
- **Full session lifecycle.** Request → Confirmed → Completed, with decline, cancel (both sides) and reschedule, plus star ratings and reviews after the session.
- **Notifications with no paid backend.** Every booking event creates an in-app notification (bell with unread badge). The phone shows it immediately while the app is open, and an Android WorkManager job delivers it within about 15 minutes when the app is closed.
- **Admin control panel.** Dashboard statistics, therapist approval with document review, client and session management, search and status filters, and therapist reports.
- **Sign in your way.** Email and password, Google and Sign in with Apple.
- **Production basics.** Firebase Crashlytics, role-based routing on start-up, release signing via `key.properties`, unit tests and an end-to-end integration test.

## Screenshots

<sub>Screenshots of the running app are in <a href="docs/screenshots">docs/screenshots</a>.</sub>

## Features by role

| Client | Therapist | Admin |
|---|---|---|
| Sign up with email, Google or Apple | Register with license and insurance photos | Dashboard with live statistics |
| Search therapists by name or massage type | "Waiting for approval" banner until approved | Approve, reject or re-approve therapists |
| Featured therapists and full list | Dashboard: today's sessions and average rating | View each therapist's license and insurance |
| Therapist profile, specialties and pricing | Accept or decline new requests | Manage clients (active / inactive, search) |
| Book: type, date, time, home or hotel, notes | Bookings tab with status filters | Manage sessions: confirm, complete, cancel |
| Saved addresses, picked with one tap | Reschedule within working hours | See client ratings and reviews |
| Booking history: upcoming and past | Mark past sessions as completed | See therapist notes and reports |
| Cancel, rate (1-5 stars + review), rebook | Weekly availability (working days, on/off) | |
| Notifications bell and phone alerts | Private client feedback, report to admin | |
| Edit profile, change password, help & support | Notifications bell and phone alerts | |

## How a booking works

```mermaid
sequenceDiagram
    autonumber
    actor Client
    participant App as Flutter app
    participant DB as Cloud Firestore
    actor Therapist

    Client->>App: Pick therapist, type, date, time, address
    App->>DB: Read therapist availability + existing bookings
    alt past, outside working hours or overlapping
        App-->>Client: "Time not available" with the reason
    else slot is free
        App->>DB: Create booking (status: pending)
        App->>DB: Notification for the therapist
        DB-->>Therapist: "New booking request"
        Therapist->>App: Accept / Decline / Reschedule
        App->>DB: Update booking + notification for the client
        DB-->>Client: "Booking confirmed"
        Therapist->>App: Mark as completed (after the session)
        DB-->>Client: "How was your session?"
        Client->>App: Rate 1-5 stars + review
        App->>DB: Save rating, update therapist average
    end
```

### Booking lifecycle

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Pending: Client books
    Pending --> Confirmed: Therapist accepts
    Pending --> Cancelled: Therapist declines / client cancels
    Confirmed --> Confirmed: Therapist reschedules
    Confirmed --> Cancelled: Either side cancels
    Confirmed --> Completed: Therapist marks complete
    Completed --> Rated: Client rates the session
    Rated --> [*]
    Cancelled --> [*]
```

### Therapist onboarding

```mermaid
stateDiagram-v2
    direction LR
    [*] --> Pending: Registers with license + insurance
    Pending --> Approved: Admin approves
    Pending --> Rejected: Admin rejects
    Rejected --> Approved: Admin re-approves
    Approved --> Bookable: Visible to clients
```

## Architecture

```mermaid
flowchart LR
    subgraph Phone["📱 Flutter app (GetX)"]
        UI["Role screens<br/>Client · Therapist · Admin"]
        Auth["AuthService<br/>email · Google · Apple"]
        Notify["NotificationService<br/>listener + local alerts"]
        Rules["Booking rules<br/>hours · overlap · past"]
        UI --> Auth
        UI --> Rules
        UI --> Notify
    end

    subgraph Firebase["☁️ Firebase"]
        FA["Authentication"]
        FS[("Cloud Firestore<br/>users · bookings · notifications<br/>therapist_documents · admins")]
        CR["Crashlytics"]
    end

    WM["Android WorkManager<br/>15-min background check"]

    Auth <--> FA
    UI <-- "real-time streams" --> FS
    Notify <--> FS
    WM -- "undelivered notifications" --> FS
    WM --> Notify
    Phone -- "crash reports" --> CR
```

On start-up the app reads the signed-in user's role and routes them to the right home screen (admin dashboard, client home, therapist dashboard, or role selection for new accounts). See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for details.

### Firestore data model

| Collection | Key fields |
|---|---|
| `users/{uid}` | `name`, `email`, `phone`, `address`, `role` (`client` / `therapist`), `savedAddresses[]`, `notificationsEnabled`; therapists also: `massageTypes[]`, `pricing{}`, `serviceRadius`, `yearsOfExperience`, `isApproved`, `isActive`, `workingDays{}`, `isAvailable`, `rating`, `ratingCount` |
| `bookings/{id}` | `clientId`, `clientName`, `therapistId`, `therapistName`, `massageType`, `date`, `duration`, `locationType`, `location`, `notes`, `price`, `status`, `rating`, `review`, `therapistFeedback{note, rating, violation}` |
| `notifications/{id}` | `userId`, `title`, `body`, `bookingId`, `read`, `pushed`, `createdAt` |
| `therapist_documents/{uid}` | `license`, `insurance` (compressed images), `uploadedAt` |
| `admins/{id}` | `email` |

## Tech stack

| Layer | Technology |
|---|---|
| Mobile app | Flutter, Dart 3, GetX (state, navigation, DI) |
| Backend | Firebase Authentication, Cloud Firestore, Firebase Crashlytics |
| Sign-in | Email/password, `google_sign_in`, `sign_in_with_apple` |
| Notifications | Firestore listener, `flutter_local_notifications`, `workmanager` |
| Device | `geolocator` + `geocoding` (therapist address), `image_picker` (documents) |
| Quality | `flutter_test` unit tests, `integration_test` end-to-end flow |

## Project structure

```
.
├── lib/
│   ├── core/
│   │   ├── admin/        # admin dashboard, therapists, clients, sessions
│   │   ├── models/       # session, profile and feedback models
│   │   ├── services/     # auth, notifications, admin Firestore service
│   │   └── utils/        # shared widgets, colours, helpers
│   ├── data/controllers/ # GetX controllers: booking, sessions, profile, rating...
│   ├── ui/
│   │   ├── screens/      # client, therapist, login, role selection, splash
│   │   └── widgets/      # bottom navigation, image view
│   └── main.dart         # Firebase, Crashlytics, notifications start-up
├── assets/               # app icon and images
├── test/                 # unit tests (booking rules, session status, auth messages)
├── integration_test/     # end-to-end client + therapist flow
└── docs/                 # architecture, changelog, screenshots
```

## Getting started

### Prerequisites

- Flutter SDK (stable channel, Dart 3.9 or newer)
- Android Studio or the Android SDK (API 37), JDK 17+
- An Android phone or emulator

### Run

```bash
git clone https://github.com/SMAmjad/J.P.Wellness.git
cd J.P.Wellness
flutter pub get
flutterfire configure      # creates lib/firebase_options.dart and google-services.json
flutter run
```

The Firebase configuration files are not committed. Generate them for your own Firebase project with the [FlutterFire CLI](https://firebase.google.com/docs/flutter/setup) (see [below](#using-your-own-firebase-project)).

### Admin access

An account becomes an admin when its email is listed in the `admins` collection. Signing in with that email opens the admin dashboard.

### Tests

```bash
flutter analyze
flutter test                                   # unit tests
flutter test integration_test -d <device> \
  --dart-define=QA_THERAPIST_EMAIL=... \
  --dart-define=QA_THERAPIST_PASSWORD=...      # end-to-end flow
```

### Release build

Create `android/key.properties` (git-ignored) pointing to your upload keystore:

```properties
storeFile=../upload-keystore.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

Without it, release builds fall back to the debug key, which works locally but cannot be uploaded to the Play Store.

## Using your own Firebase project

1. Create a Firebase project and enable **Email/Password**, **Google** and **Apple** sign-in, plus **Cloud Firestore** and **Crashlytics**.
2. Run `flutterfire configure` to regenerate `lib/firebase_options.dart` and `android/app/google-services.json`.
3. For Google sign-in on Android, add the app's SHA-1 fingerprint in the Firebase console and set the web client ID in `lib/core/services/auth_service.dart`.
4. Add your admin email to the `admins` collection.

## Security notes

- Firebase configuration (`lib/firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) is git-ignored and generated per environment. Restrict the API keys to the app's package name and bundle ID in Google Cloud Console.
- Access must be enforced with Firestore Security Rules deployed to the project, for example: users edit only their own profile, nobody can approve themselves, bookings are readable only by their client, therapist and admins.
- License and insurance photos are stored compressed in Firestore so the app needs no paid storage plan. Move them to Cloud Storage with restricted access for production scale.

## Roadmap

- [ ] In-app payments
- [ ] Firestore Security Rules and Play Store release
- [ ] Server-sent push notifications (Cloud Functions + FCM) for instant alerts when the app is closed
- [ ] In-app chat between client and therapist
- [ ] iOS release

## License

Released under the [MIT License](LICENSE). © 2026 Sheikh Muhammad Amjad.
