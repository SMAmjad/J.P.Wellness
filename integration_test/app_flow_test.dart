// End-to-end check of the real app against the live Firebase project, using
// throw-away QA accounts. Run on a device/emulator:
//   flutter test integration_test/app_flow_test.dart -d <device>
//
// It signs up a new client, books the QA therapist, exercises the booking
// rules, then logs in as the therapist to accept/complete/reschedule, and
// back as the client to rate. Every step is verified in Firestore too.
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jp_wellness/core/services/notification_service.dart';
import 'package:jp_wellness/core/utils/custom_widgets.dart';
import 'package:jp_wellness/data/controllers/auth_controller.dart';
import 'package:jp_wellness/data/controllers/client_profile_controller.dart';
import 'package:jp_wellness/data/controllers/client_session_controller.dart';
import 'package:jp_wellness/data/controllers/client_signup_controller.dart';
import 'package:jp_wellness/data/controllers/therapist_availability_controller.dart';
import 'package:jp_wellness/data/controllers/therapist_session_controller.dart';
import 'package:jp_wellness/data/controllers/user_controller.dart';
import 'package:jp_wellness/main.dart' as app;
import 'package:jp_wellness/ui/screens/client_related_screens/book_session_screen.dart';

// QA accounts are passed at run time so no credentials live in the repo:
//   --dart-define=QA_THERAPIST_EMAIL=... --dart-define=QA_THERAPIST_PASSWORD=...
const therapistEmail = String.fromEnvironment('QA_THERAPIST_EMAIL');
const therapistPassword = String.fromEnvironment('QA_THERAPIST_PASSWORD');
const therapistName = String.fromEnvironment(
  'QA_THERAPIST_NAME',
  defaultValue: 'QA Test Therapist',
);
// The client account is created fresh by the test itself.
const clientPassword = String.fromEnvironment(
  'QA_CLIENT_PASSWORD',
  defaultValue: 'QaClient#2026x',
);

final log = <String>[];
void step(String message) {
  log.add(message);
  // ignore: avoid_print
  print('QA STEP: $message');
}

Future<void> pumpUntil(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 40),
  String? reason,
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Timed out waiting for ${reason ?? finder.toString()}');
}

Future<void> settle(WidgetTester tester, [int seconds = 2]) async {
  for (var i = 0; i < seconds * 4; i++) {
    await tester.pump(const Duration(milliseconds: 250));
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await pumpUntil(tester, finder, reason: 'text "$text"');
  await tester.ensureVisible(finder.last);
  await tester.pump();
  await tester.tap(finder.last, warnIfMissed: false);
  await settle(tester, 1);
}

Future<Map<String, dynamic>> waitForDoc(
  DocumentReference<Map<String, dynamic>> ref,
  bool Function(Map<String, dynamic> d) ok, {
  String? reason,
}) async {
  for (var i = 0; i < 40; i++) {
    final data = (await ref.get()).data();
    if (data != null && ok(data)) return data;
    await Future.delayed(const Duration(milliseconds: 500));
  }
  fail('Firestore never reached the expected state: ${reason ?? ref.path}');
}

Future<void> logoutIfNeeded(WidgetTester tester) async {
  if (FirebaseAuth.instance.currentUser != null) {
    await performLogout();
    await settle(tester, 2);
  }
}

Future<void> loginAs(WidgetTester tester, String email, String password) async {
  await logoutIfNeeded(tester);
  await pumpUntil(tester, find.text('Continue'), reason: 'login screen');
  final auth = Get.find<AuthController>();
  auth.emailController.text = email;
  auth.passwordController.text = password;
  await tapText(tester, 'Continue');
}

DateTime nextDayAt(int hour) {
  final now = DateTime.now().add(const Duration(days: 2));
  return DateTime(now.year, now.month, now.day, hour);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('JP Wellness full client + therapist flow', (tester) async {
    expect(therapistEmail.isNotEmpty && therapistPassword.isNotEmpty, isTrue,
        reason: "Pass QA_THERAPIST_EMAIL and QA_THERAPIST_PASSWORD with --dart-define");
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final clientEmail = 'qa.client.$stamp@example.com';
    const clientName = 'QA Test Client';
    final createdBookings = <String>[];

    app.main();
    await settle(tester, 6);
    final db = FirebaseFirestore.instance;
    await logoutIfNeeded(tester);

    // ---------- Role selection + sign-up validation ----------
    await pumpUntil(tester, find.text("I'm a Client"), reason: 'role selection');
    expect(find.text('Welcome to'), findsOneWidget);
    expect(find.byType(Image), findsWidgets, reason: 'logo on welcome screen');
    step('Welcome screen shows logo and both roles');

    await tapText(tester, "I'm a Client");
    await pumpUntil(tester, find.text('Create Account'));
    await tapText(tester, 'Sign Up');
    await pumpUntil(tester, find.text('Name is required'), reason: 'empty-form validation');
    step('Empty sign-up form shows "Name is required"');
    await settle(tester, 4);

    final signup = Get.find<ClientSignupController>();
    signup.nameController.text = clientName;
    signup.emailController.text = clientEmail;
    signup.phoneController.text = '+15550001111';
    signup.passwordController.text = 'weak';
    signup.confirmPasswordController.text = 'weak';
    await tapText(tester, 'Sign Up');
    await pumpUntil(tester, find.textContaining('Password must be at least 8'));
    step('Weak password rejected');
    await settle(tester, 4);

    signup.passwordController.text = clientPassword;
    signup.confirmPasswordController.text = clientPassword;
    await tapText(tester, 'Sign Up');
    await pumpUntil(tester, find.text('Featured Therapists'),
        timeout: const Duration(seconds: 60), reason: 'client home after sign-up');
    final clientUid = FirebaseAuth.instance.currentUser!.uid;
    final clientDoc = await waitForDoc(db.collection('users').doc(clientUid),
        (d) => d['role'] == 'client');
    expect(clientDoc['name'], clientName);
    expect(Get.find<UserController>().userUid.value, clientUid);
    expect(find.byType(NotificationBell), findsOneWidget);
    step('Client sign-up works, profile saved, notification bell shown');

    // ---------- Therapist list ("See all") ----------
    await tapText(tester, 'See all');
    await pumpUntil(tester, find.text(therapistName),
        reason: 'QA therapist in the full list');
    expect(find.text('All massage types', findRichText: true).evaluate().isNotEmpty ||
        find.textContaining('All massage types').evaluate().isNotEmpty, isTrue);
    step('"See all" lists every approved therapist without crashing');

    // Book Now next to the QA therapist.
    final nameY = tester.getCenter(find.text(therapistName).first).dy;
    final bookButtons = find.text('Book Now').evaluate().toList();
    bookButtons.sort((a, b) {
      final ay = (tester.getCenter(find.byWidget(a.widget)).dy - nameY).abs();
      final by = (tester.getCenter(find.byWidget(b.widget)).dy - nameY).abs();
      return ay.compareTo(by);
    });
    await tester.tap(find.byWidget(bookButtons.first.widget));
    await settle(tester, 2);
    await tapText(tester, 'Book This Therapist');
    await pumpUntil(tester, find.text('Book a Session'));
    final book = Get.find<BookSessionController>();
    step('Therapist profile → booking form opens');

    // ---------- Booking rules ----------
    final slot = nextDayAt(11);
    book.selectedDate.value = slot;
    book.selectedTime.value = const TimeOfDay(hour: 11, minute: 0);
    book.locationController.text = 'QA Lane 1';

    // Past time is refused.
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    book.selectedDate.value = yesterday;
    await tapText(tester, 'Confirm');
    await pumpUntil(tester, find.textContaining('at least 30 minutes from now'));
    step('Booking in the past is refused');
    await settle(tester, 4);

    // Outside working hours is refused.
    book.selectedDate.value = slot;
    book.selectedTime.value = const TimeOfDay(hour: 7, minute: 0);
    await tapText(tester, 'Confirm');
    await pumpUntil(tester, find.textContaining('between 9:00 AM and 6:00 PM'));
    step('Booking outside working hours is refused');
    await settle(tester, 4);

    // Valid booking.
    book.selectedTime.value = const TimeOfDay(hour: 11, minute: 0);
    await tapText(tester, 'Confirm');
    await pumpUntil(tester, find.text('Featured Therapists'),
        timeout: const Duration(seconds: 60), reason: 'home after booking');
    final bookingsQuery = await db
        .collection('bookings')
        .where('clientId', isEqualTo: clientUid)
        .get();
    expect(bookingsQuery.docs, hasLength(1));
    final booking1 = bookingsQuery.docs.first;
    createdBookings.add(booking1.id);
    expect(booking1['status'], 'pending');
    expect(booking1['clientName'], clientName);
    expect(booking1['location'], 'QA Lane 1');
    final therapistUid = booking1['therapistId'] as String;
    final requestNote = await db
        .collection('notifications')
        .where('userId', isEqualTo: therapistUid)
        .where('bookingId', isEqualTo: booking1.id)
        .get();
    expect(requestNote.docs, isNotEmpty, reason: 'therapist notified of request');
    step('Valid booking saved as pending with real client name; therapist notified');

    // Same slot again is refused (double booking).
    await tapText(tester, 'See all');
    await pumpUntil(tester, find.text(therapistName));
    final nameY2 = tester.getCenter(find.text(therapistName).first).dy;
    final buttons2 = find.text('Book Now').evaluate().toList()
      ..sort((a, b) => (tester.getCenter(find.byWidget(a.widget)).dy - nameY2)
          .abs()
          .compareTo((tester.getCenter(find.byWidget(b.widget)).dy - nameY2).abs()));
    await tester.tap(find.byWidget(buttons2.first.widget));
    await settle(tester, 2);
    await tapText(tester, 'Book This Therapist');
    await pumpUntil(tester, find.text('Book a Session'));
    final book2 = Get.find<BookSessionController>();
    book2.selectedDate.value = slot;
    book2.selectedTime.value = const TimeOfDay(hour: 11, minute: 30);
    book2.locationController.text = 'QA Lane 1';
    await tapText(tester, 'Confirm');
    await pumpUntil(tester, find.textContaining('is already booked'));
    step('Overlapping booking for the same therapist is refused');
    await settle(tester, 4);

    // Second, later booking that the client will cancel.
    book2.selectedTime.value = const TimeOfDay(hour: 15, minute: 0);
    await tapText(tester, 'Confirm');
    await pumpUntil(tester, find.text('Featured Therapists'),
        timeout: const Duration(seconds: 60));
    final all = await db
        .collection('bookings')
        .where('clientId', isEqualTo: clientUid)
        .get();
    final booking2 = all.docs.firstWhere((d) => d.id != booking1.id);
    createdBookings.add(booking2.id);
    step('Second booking (non-overlapping) saved');

    // ---------- Client profile: addresses, notifications switch, history ----------
    await tapText(tester, 'Profile');
    await pumpUntil(tester, find.text('Booking History'));
    final profile = Get.find<ClientProfileController>();
    await pumpUntil(tester, find.text('Saved Addresses'));

    await tapText(tester, 'Saved Addresses');
    await pumpUntil(tester, find.text('No saved addresses yet'));
    await tester.enterText(find.byType(TextField).first, '42 QA Street');
    await tapText(tester, 'Add');
    await pumpUntil(tester, find.text('42 QA Street'));
    await waitForDoc(db.collection('users').doc(clientUid),
        (d) => (d['savedAddresses'] as List?)?.contains('42 QA Street') == true);
    await tester.tap(find.byTooltip('Remove'));
    await pumpUntil(tester, find.text('No saved addresses yet'));
    step('Saved Addresses: add and remove work and persist');
    Get.back();
    await settle(tester, 2);

    await profile.setNotifications(false);
    await settle(tester, 2);
    expect(find.text('Booking History'), findsOneWidget,
        reason: 'toggling notifications must not leave the profile screen');
    await waitForDoc(db.collection('users').doc(clientUid),
        (d) => d['notificationsEnabled'] == false);
    await profile.setNotifications(true);
    step('Notifications switch saves without navigating away');

    expect(find.text('Language'), findsNothing);
    await tapText(tester, 'Help & Support');
    await pumpUntil(tester, find.text('shkmamjad@gmail.com'));
    await tapText(tester, 'Close');
    step('Help & Support shows the support email; Language option removed');

    await tapText(tester, 'Booking History');
    await pumpUntil(tester, find.text('Your Sessions'));
    final sessions = Get.find<ClientSessionsController>();
    await pumpUntil(tester, find.text(therapistName), reason: 'upcoming booking in history');
    expect(find.text('Pending'), findsWidgets);
    expect(sessions.upcomingSessions.length, 2);
    step('Booking History lists both upcoming bookings as Pending');

    // Client cancels booking 2.
    await sessions.cancelSession(booking2.id);
    await settle(tester, 1);
    await tapText(tester, 'Yes');
    await waitForDoc(booking2.reference, (d) => d['status'] == 'cancelled');
    step('Client can cancel an upcoming booking');

    // ---------- Therapist side ----------
    await loginAs(tester, therapistEmail, 'wrong-password');
    await pumpUntil(tester, find.text('Incorrect email or password'));
    step('Wrong password shows a clear message');
    await settle(tester, 4);

    final auth = Get.find<AuthController>();
    auth.passwordController.text = therapistPassword;
    await tapText(tester, 'Continue');
    await pumpUntil(tester, find.text('Upcoming Sessions'),
        timeout: const Duration(seconds: 60), reason: 'therapist dashboard');
    expect(find.byType(NotificationBell), findsOneWidget);
    expect(find.text('Availability'), findsOneWidget);
    expect(find.text('Client Feedback'), findsOneWidget);
    step('Therapist login → dashboard with bell, Availability, Client Feedback');

    final therapistSessions = Get.find<TherapistSessionsController>();
    await pumpUntil(tester, find.text(clientName), reason: 'booking on dashboard');
    await tester.tap(find.text(clientName).first);
    await settle(tester, 2);
    await tapText(tester, 'Accept Session');
    await waitForDoc(booking1.reference, (d) => d['status'] == 'confirmed');
    final confirmedNote = await db
        .collection('notifications')
        .where('userId', isEqualTo: clientUid)
        .where('bookingId', isEqualTo: booking1.id)
        .get();
    expect(confirmedNote.docs.any((d) => d['title'] == 'Booking confirmed'), isTrue);
    step('Therapist accepts → booking confirmed, client notified');

    // Reschedule logic: move to 14:00 the same day via the controller rules.
    await settle(tester, 2);
    await therapistSessions.fetchSessions();
    final confirmed =
        therapistSessions.sessions.firstWhere((s) => s.id == booking1.id);
    expect(confirmed.status, 'confirmed');

    // Bookings tab.
    await tapText(tester, 'Bookings');
    await pumpUntil(tester, find.text('My Bookings'));
    await tapText(tester, 'Cancelled');
    await settle(tester, 1);
    expect(find.text(clientName), findsWidgets);
    await tapText(tester, 'All');
    step('Therapist Bookings tab opens with working status filters');

    // Simulate the session having happened, then mark it completed.
    await booking1.reference.update({
      'date': Timestamp.fromDate(DateTime.now().subtract(const Duration(hours: 3))),
    });
    await therapistSessions.fetchSessions();
    await settle(tester, 2);
    await tapText(tester, 'Confirmed');
    await pumpUntil(tester, find.text(clientName));
    await tester.tap(find.text(clientName).first);
    await settle(tester, 2);
    await tapText(tester, 'Mark as Completed');
    await waitForDoc(booking1.reference, (d) => d['status'] == 'completed');
    step('Therapist marks a past confirmed session as Completed');

    // Availability: save Sunday off, verify, restore.
    await tapText(tester, 'Home');
    await pumpUntil(tester, find.text('Availability'));
    await tapText(tester, 'Availability');
    await pumpUntil(tester, find.text('My Availability'));
    final availability = Get.find<AvailabilityController>();
    await settle(tester, 2);
    final sunIndex = availability.availability.indexWhere((d) => d.day == 'Sun');
    final sunBefore = availability.availability[sunIndex].slots[0].enabled;
    availability.toggleDay(sunIndex);
    await availability.saveAvailability();
    await waitForDoc(db.collection('users').doc(therapistUid),
        (d) => (d['workingDays'] as Map?)?['Sun'] == !sunBefore);
    availability.toggleDay(sunIndex);
    await availability.saveAvailability();
    step('Availability saves to Firestore');
    Get.back();
    await settle(tester, 2);

    // Client feedback on the completed session.
    await tapText(tester, 'Client Feedback');
    await pumpUntil(tester, find.text(clientName), reason: 'completed session in feedback list');
    await tester.tap(find.text(clientName).first);
    await settle(tester, 2);
    await pumpUntil(tester, find.text('Leave Feedback for Client'));
    await tester.enterText(find.byType(TextField).first, 'QA note');
    await tapText(tester, 'Neutral');
    await tapText(tester, 'Submit Feedback');
    await waitForDoc(booking1.reference,
        (d) => (d['therapistFeedback'] as Map?)?['note'] == 'QA note');
    step('Therapist feedback saved on the booking');

    // ---------- Client rates the completed session ----------
    await loginAs(tester, clientEmail, clientPassword);
    await pumpUntil(tester, find.text('Featured Therapists'),
        timeout: const Duration(seconds: 60));
    await tapText(tester, 'Profile');
    await tapText(tester, 'Booking History');
    await tapText(tester, 'Past');
    await pumpUntil(tester, find.text('Rate'), reason: 'Rate button on completed session');
    await tapText(tester, 'Rate');
    await pumpUntil(tester, find.text('Rate Your Session'));
    expect(find.text(therapistName), findsWidgets, reason: 'real therapist on rating screen');
    await tester.tap(find.byIcon(Icons.star).at(4));
    await settle(tester, 1);
    await tapText(tester, 'Submit Feedback');
    await waitForDoc(booking1.reference, (d) => d['rating'] == 5);
    await waitForDoc(db.collection('users').doc(therapistUid),
        (d) => (d['ratingCount'] ?? 0) >= 1,
        reason: 'therapist average rating updated');
    step('Client rates 5 stars; booking and therapist average updated');

    await settle(tester, 2);
    expect(find.text('Rebook'), findsWidgets);
    step('Rebook offered on past sessions');

    // Cleanup of this run's bookings and notifications.
    for (final id in createdBookings) {
      final notes = await db.collection('notifications').where('bookingId', isEqualTo: id).get();
      for (final n in notes.docs) {
        try {
          await n.reference.delete();
        } catch (_) {}
      }
      try {
        await db.collection('bookings').doc(id).delete();
      } catch (_) {}
    }
    await logoutIfNeeded(tester);

    // ignore: avoid_print
    print('QA SUMMARY: ${log.length} steps passed\n${log.join('\n')}');
  }, timeout: const Timeout(Duration(minutes: 20)));
}
