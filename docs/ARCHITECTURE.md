# Architecture

JP Wellness is a single Flutter app that serves three roles. State, navigation and dependency injection use GetX; all data lives in Firebase.

## Start-up

1. `main.dart` initialises Firebase, Crashlytics (collection on in release builds), the local-notification plugin and the Android WorkManager dispatcher, then registers the app-wide services (`UserController`, `FirebaseAdminService`, `NotificationService`).
2. The splash screen calls `AuthService.routeSignedInUser`:
   - email in the `admins` collection → admin dashboard
   - `users/{uid}.role == client` → client home
   - `users/{uid}.role == therapist` → therapist dashboard
   - no profile yet → role selection
3. For clients and therapists, the notification listener starts for that user.

Logging out (`performLogout`) stops notifications, signs out of Firebase and Google, clears the cached user and disposes every per-user controller, so the next account never sees the previous account's data.

## Authentication (`lib/core/services/auth_service.dart`)

| Method | Notes |
|---|---|
| Email / password | Firebase Auth; error codes mapped to clear messages (`invalid-credential` → "Incorrect email or password") |
| Google | `google_sign_in` 7.x, initialised once at start-up with the web client ID |
| Apple | Uses a SHA-256 nonce as Firebase requires; the name Apple shares on first sign-in is saved |

Social sign-up from the client screen creates `users/{uid}` with role `client` only if no profile exists, so an existing therapist is never turned into a client.

## Booking rules (`TherapistAvailability.check` and `BookSessionController._checkSlot`)

A new booking is refused when:

- it starts less than 30 minutes from now,
- the therapist has turned availability off,
- the day is not one of the therapist's working days (default Monday to Friday),
- it starts before 9:00 AM or ends after 6:00 PM,
- it overlaps any pending or confirmed booking of the same therapist.

The same hours and overlap checks apply when a therapist reschedules.

## Notifications (`lib/core/services/notification_service.dart`)

Every booking event writes a document to `notifications` for the person who should hear about it:

| Event | Recipient |
|---|---|
| New booking request | Therapist |
| Confirmed / declined / cancelled / rescheduled / completed | Client |
| Client cancels | Therapist |
| Client rates a session | Therapist |
| Admin approves / rejects | Therapist |

Delivery needs no paid backend:

- **App open or in the background:** a Firestore listener shows a system notification immediately.
- **App closed (Android):** a WorkManager job runs about every 15 minutes and shows anything not yet delivered.
- Each document has a `pushed` flag that is set before showing it, so the listener and the background job never show the same alert twice.
- The bell icon shows the unread count; opening the list marks everything as read.
- The client's *Notifications* switch (`users/{uid}.notificationsEnabled`) turns phone alerts off.

## Ratings

When a client rates a finished session, the rating and review are saved on the booking, and the therapist's `rating` and `ratingCount` are recalculated from all of their rated bookings. The therapist dashboard computes its average from bookings too, so it is correct even if that update fails.

## Therapist documents

License and insurance photos are compressed on the phone (max 1000 px wide, 55% quality) and stored base64-encoded in `therapist_documents/{uid}`, separate from `users` so profile reads stay small. Admins open them from the *Documents* button on each therapist card.

## Admin panel (`lib/core/admin/`)

- **Dashboard:** totals for clients, therapists, pending approvals and sessions.
- **Therapists:** status is derived from the stored flags (`isActive == false` → rejected, `isApproved` → approved, otherwise pending); filter, search by name, email or massage type, approve, reject, re-approve, view documents.
- **Clients:** active / inactive filter, search by name, email or phone.
- **Sessions:** status filter, search by client, therapist, massage type or location; shows client ratings, therapist notes and a red *Reported* badge when a therapist files a formal report.
