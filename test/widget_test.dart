import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jp_wellness/core/models/data_models.dart';
import 'package:jp_wellness/core/services/auth_service.dart';
import 'package:jp_wellness/data/controllers/therapist_availability_controller.dart';

SessionModel _session({
  required String status,
  required DateTime date,
  int duration = 60,
}) =>
    SessionModel(
      id: 'b1',
      clientId: 'c1',
      clientName: 'Client',
      clientImage: '',
      sessionType: 'Swedish',
      date: date,
      duration: duration,
      location: 'Home',
      locationAddress: '',
      amount: 100,
      status: status,
    );

void main() {
  // 2030-01-07 is a Monday, 2030-01-12 a Saturday.
  final monday10am = DateTime(2030, 1, 7, 10);
  final saturday10am = DateTime(2030, 1, 12, 10);

  group('TherapistAvailability.check', () {
    test('accepts a weekday slot inside working hours by default', () {
      expect(TherapistAvailability.check(null, monday10am, 60), isNull);
    });

    test('rejects weekends by default', () {
      expect(TherapistAvailability.check(null, saturday10am, 60),
          contains('Saturday'));
    });

    test('respects the therapist\'s saved working days', () {
      final data = {
        'workingDays': {'Mon': false, 'Sat': true},
      };
      expect(TherapistAvailability.check(data, monday10am, 60), isNotNull);
      expect(TherapistAvailability.check(data, saturday10am, 60), isNull);
    });

    test('rejects sessions that start early or run past closing', () {
      expect(TherapistAvailability.check(null, DateTime(2030, 1, 7, 8), 60),
          isNotNull);
      expect(TherapistAvailability.check(null, DateTime(2030, 1, 7, 17, 30), 60),
          isNotNull);
      expect(TherapistAvailability.check(null, DateTime(2030, 1, 7, 17), 60),
          isNull);
    });

    test('rejects everything when the therapist is not available', () {
      expect(
        TherapistAvailability.check({'isAvailable': false}, monday10am, 60),
        contains('not taking bookings'),
      );
    });
  });

  group('SessionModel.isFinished', () {
    final past = DateTime.now().subtract(const Duration(days: 1));
    final future = DateTime.now().add(const Duration(days: 1));

    test('completed sessions are finished', () {
      expect(_session(status: 'completed', date: future).isFinished, isTrue);
    });

    test('confirmed sessions are finished once their time has passed', () {
      expect(_session(status: 'confirmed', date: past).isFinished, isTrue);
      expect(_session(status: 'confirmed', date: future).isFinished, isFalse);
    });

    test('pending and cancelled sessions are never finished', () {
      expect(_session(status: 'pending', date: past).isFinished, isFalse);
      expect(_session(status: 'cancelled', date: past).isFinished, isFalse);
    });
  });

  group('AuthService.messageFor', () {
    test('maps the modern invalid-credential code to a friendly message', () {
      expect(
        AuthService.messageFor(FirebaseAuthException(code: 'invalid-credential')),
        'Incorrect email or password',
      );
    });

    test('falls back to a generic message for unknown errors', () {
      expect(AuthService.messageFor(Exception('boom')),
          'Something went wrong. Please try again');
    });
  });
}
