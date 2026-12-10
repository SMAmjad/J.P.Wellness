# Changelog

## 1.0.0

### Client
- Sign up and log in with email, Google or Apple.
- Home with search (name or massage type), massage-type chips and featured therapists.
- Therapist list, profile, specialties and pricing.
- Booking with massage type, date, time, home or hotel, address and notes; saved addresses can be picked with one tap.
- Booking rules: no past times, only the therapist's working days and hours, no overlapping bookings.
- Booking history with upcoming and past sessions, status badges, cancel, rate (stars, mood, review) and rebook.
- Profile: edit details, saved addresses, notifications switch, change password, help & support.

### Therapist
- Registration with location, specialties, pricing, license and insurance photos.
- "Waiting for approval" banner until an admin approves the profile.
- Dashboard with today's sessions, average rating, availability and client-feedback shortcuts.
- Accept, decline, cancel, reschedule and mark sessions as completed.
- Bookings tab with status filters.
- Weekly availability (working days and an on/off switch).
- Private client feedback with an option to report to the admin.

### Admin
- Dashboard statistics.
- Therapist approval, rejection and re-approval, with license and insurance review.
- Client and session management with search and filters.
- Client ratings, therapist notes and reports on each session.

### Platform
- In-app notification centre with unread badge and phone alerts (instant while the app runs, about every 15 minutes in the background on Android).
- Firebase Crashlytics.
- Role-based routing on start-up and a full logout that clears per-user data.
- Release signing through `android/key.properties`.
- Gradle 9.5, Android Gradle Plugin 9.3, Kotlin 2.4, compile SDK 37.
- Unit tests and an end-to-end integration test.
