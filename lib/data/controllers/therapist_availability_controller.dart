import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/models/data_models.dart';
import 'user_controller.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

/// Weekly working days for a therapist. Stored on the therapist's user
/// document as `workingDays: {Mon: true, ...}` plus `isAvailable`, and checked
/// when a client books (see [TherapistAvailability.check]).
class AvailabilityController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final availability = TherapistAvailability.days
      .map((d) => DayAvailability(day: d, slots: [
            TimeSlot(
              start: TherapistAvailability.startLabel,
              end: TherapistAvailability.endLabel,
              enabled: TherapistAvailability.defaultDays[d]!,
            ),
          ]))
      .toList()
      .obs;

  final isAvailable = true.obs;
  final isSaving = false.obs;

  String get _uid => Get.find<UserController>().userUid.value;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      final doc = await _firestore.collection('users').doc(_uid).get();
      final data = doc.data();
      if (data == null) return;
      final saved = data['workingDays'] as Map<String, dynamic>?;
      if (saved != null) {
        for (final day in availability) {
          day.slots[0].enabled = saved[day.day] == true;
        }
        availability.refresh();
      }
      isAvailable.value = data['isAvailable'] ?? true;
    } catch (e) {
      debugPrint('Could not load availability: $e');
    }
  }

  void toggleDay(int dayIndex) {
    availability[dayIndex].slots[0].enabled = !availability[dayIndex].slots[0].enabled;
    availability.refresh();
  }

  void toggleAvailability() {
    isAvailable.value = !isAvailable.value;
  }

  Future<void> saveAvailability() async {
    try {
      isSaving.value = true;
      await _firestore.collection('users').doc(_uid).update({
        'workingDays': {
          for (final day in availability) day.day: day.slots[0].enabled,
        },
        'isAvailable': isAvailable.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      showAppSnack(
        'Success',
        'Availability saved successfully!',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      showAppSnack(
        'Error',
        'Could not save availability. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }
}

/// Shared working-hours rules used by the availability screen and booking.
class TherapistAvailability {
  static const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const defaultDays = {
    'Mon': true, 'Tue': true, 'Wed': true, 'Thu': true, 'Fri': true,
    'Sat': false, 'Sun': false,
  };
  static const startHour = 9;
  static const endHour = 18;
  static const startLabel = '9:00 AM';
  static const endLabel = '6:00 PM';

  /// Returns an error message if the therapist can't take a session that
  /// starts at [start] and lasts [durationMinutes], or null if it's fine.
  static String? check(
    Map<String, dynamic>? therapistData,
    DateTime start,
    int durationMinutes,
  ) {
    if (therapistData?['isAvailable'] == false) {
      return 'This therapist is not taking bookings right now';
    }
    final saved = therapistData?['workingDays'] as Map<String, dynamic>?;
    final day = days[start.weekday - 1];
    final works = saved == null ? defaultDays[day]! : saved[day] == true;
    if (!works) {
      return 'This therapist does not work on ${_fullDay(start.weekday)}s';
    }
    final end = start.add(Duration(minutes: durationMinutes));
    final dayStart = DateTime(start.year, start.month, start.day, startHour);
    final dayEnd = DateTime(start.year, start.month, start.day, endHour);
    if (start.isBefore(dayStart) || end.isAfter(dayEnd)) {
      return 'Please pick a time between $startLabel and $endLabel';
    }
    return null;
  }

  static String _fullDay(int weekday) => const [
        'Monday', 'Tuesday', 'Wednesday', 'Thursday',
        'Friday', 'Saturday', 'Sunday',
      ][weekday - 1];
}
