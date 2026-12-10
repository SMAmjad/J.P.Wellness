import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/models/data_models.dart';
import 'user_controller.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

/// Therapist-side notes about clients after a finished session. Each entry is
/// one of the therapist's completed bookings; submitting stores the note on
/// that booking under `therapistFeedback`.
class FeedbackController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final feedbacks = <ClientFeedback>[].obs;
  final isLoading = true.obs;
  final Rx<ClientFeedback?> selectedFeedback = Rx<ClientFeedback?>(null);
  final isSubmitting = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchFeedbacks();
  }

  Future<void> fetchFeedbacks() async {
    final therapistId = Get.find<UserController>().userUid.value;
    try {
      isLoading.value = true;
      final snapshot = await _firestore
          .collection('bookings')
          .where('therapistId', isEqualTo: therapistId)
          .get();

      final now = DateTime.now();
      final items = <MapEntry<DateTime, ClientFeedback>>[];

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status'] ?? 'pending';
        final date = data['date'] is Timestamp
            ? (data['date'] as Timestamp).toDate()
            : now;
        final finished = status == 'completed' ||
            (status == 'confirmed' && date.isBefore(now));
        if (!finished) continue;

        final existing = data['therapistFeedback'] as Map<String, dynamic>?;
        String clientImage = '';
        String clientName = data['clientName'] ?? 'Client';
        try {
          final clientDoc =
              await _firestore.collection('users').doc(data['clientId']).get();
          if (clientDoc.exists) {
            clientName = clientDoc.data()?['name'] ?? clientName;
            clientImage = clientDoc.data()?['profileImage'] ?? '';
          }
        } catch (_) {}

        items.add(MapEntry(
          date,
          ClientFeedback(
            id: doc.id,
            clientName: clientName,
            clientImage: clientImage,
            date: DateFormat('MMM d, yyyy \'at\' h:mm a').format(date),
            location: data['massageType'] ?? '',
            duration: '${data['duration'] ?? 60} min',
            note: existing?['note'] ?? '',
            rating: existing?['rating'],
            violation: existing?['violation'] ?? false,
            submitted: existing != null,
          ),
        ));
      }

      items.sort((a, b) => b.key.compareTo(a.key));
      feedbacks.value = items.map((e) => e.value).toList();
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to load sessions',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void selectFeedback(String id) {
    final original = feedbacks.firstWhere((f) => f.id == id);
    // Edit a copy so backing out of the form leaves the list unchanged.
    selectedFeedback.value = ClientFeedback(
      id: original.id,
      clientName: original.clientName,
      clientImage: original.clientImage,
      date: original.date,
      location: original.location,
      duration: original.duration,
      note: original.note,
      rating: original.rating,
      violation: original.violation,
      submitted: original.submitted,
    );
  }

  void updateNote(String text) {
    if (selectedFeedback.value != null) {
      selectedFeedback.value!.note = text;
      selectedFeedback.refresh();
    }
  }

  void setRating(String rating) {
    if (selectedFeedback.value != null) {
      selectedFeedback.value!.rating = rating;
      selectedFeedback.refresh();
    }
  }

  void toggleViolation() {
    if (selectedFeedback.value != null) {
      selectedFeedback.value!.violation = !selectedFeedback.value!.violation;
      selectedFeedback.refresh();
    }
  }

  Future<void> submitFeedback() async {
    final feedback = selectedFeedback.value;
    if (feedback?.rating == null) {
      showAppSnack(
        'Error',
        'Please select a rating before submitting',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSubmitting.value = true;
      await _firestore.collection('bookings').doc(feedback!.id).update({
        'therapistFeedback': {
          'note': feedback.note.trim(),
          'rating': feedback.rating,
          'violation': feedback.violation,
          'submittedAt': FieldValue.serverTimestamp(),
        },
      });

      feedback.submitted = true;
      final index = feedbacks.indexWhere((f) => f.id == feedback.id);
      if (index != -1) feedbacks[index] = feedback;

      selectedFeedback.value = null;
      Get.back();
      showAppSnack(
        'Success',
        'Feedback submitted successfully!',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 2),
      );
    } catch (e) {
      showAppSnack(
        'Error',
        'Could not submit feedback. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  void goBack() {
    selectedFeedback.value = null;
    Get.back();
  }
}
