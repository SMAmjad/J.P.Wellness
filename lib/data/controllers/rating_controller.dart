import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/models/data_models.dart';
import '../../core/services/notification_service.dart';
import 'client_session_controller.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

/// Lets a client rate a finished session. The rating is stored on the booking
/// itself, and the therapist's average rating on their user document is
/// recalculated from all of their rated bookings.
class RatingController extends GetxController {
  RatingController(this.session);

  final SessionModel session;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final rating = 0.obs;
  final selectedMood = Rx<int?>(null);
  final isSubmitting = false.obs;
  final reviewController = TextEditingController();

  static const _moods = ['happy', 'neutral', 'unhappy'];

  void setRating(int value) => rating.value = value;
  void setMood(int value) => selectedMood.value = value;

  Future<void> submitFeedback() async {
    if (rating.value == 0) {
      showAppSnack(
        'Rating Required',
        'Please select a rating',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      isSubmitting.value = true;

      await _firestore.collection('bookings').doc(session.id).update({
        'rating': rating.value,
        'review': reviewController.text.trim(),
        'mood': selectedMood.value == null ? null : _moods[selectedMood.value!],
        'ratedAt': FieldValue.serverTimestamp(),
      });

      await _updateTherapistAverage();
      await NotificationService.send(
        userId: session.therapistId,
        title: 'New ${rating.value}-star rating',
        body: 'A client rated their ${session.sessionType} session on '
            '${session.formattedDate}',
        bookingId: session.id,
      );

      if (Get.isRegistered<ClientSessionsController>()) {
        await Get.find<ClientSessionsController>().fetchSessions();
      }

      Get.back();
      showAppSnack(
        'Thank you!',
        'Your feedback has been submitted',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      showAppSnack(
        'Error',
        'Could not submit your rating. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> _updateTherapistAverage() async {
    if (session.therapistId.isEmpty) return;
    try {
      final rated = await _firestore
          .collection('bookings')
          .where('therapistId', isEqualTo: session.therapistId)
          .get();
      final ratings = rated.docs
          .map((d) => d.data()['rating'])
          .whereType<num>()
          .toList();
      if (ratings.isEmpty) return;
      final average = ratings.reduce((a, b) => a + b) / ratings.length;
      await _firestore.collection('users').doc(session.therapistId).update({
        'rating': double.parse(average.toStringAsFixed(1)),
        'ratingCount': ratings.length,
      });
    } catch (e) {
      // The booking rating is already saved; the therapist dashboard also
      // computes its average from bookings, so this is best-effort.
      debugPrint('Could not update therapist average rating: $e');
    }
  }

  @override
  void onClose() {
    reviewController.dispose();
    super.onClose();
  }
}

class RateSessionScreen extends StatelessWidget {
  RateSessionScreen({Key? key, required this.session}) : super(key: key) {
    controller = Get.put(RatingController(session), tag: session.id);
  }

  final SessionModel session;
  late final RatingController controller;

  @override
  Widget build(BuildContext context) {
    final hasImage = session.clientImage.startsWith('http') &&
        !session.clientImage.contains('placeholder');

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.grey[100],
        elevation: 0,
        title: const Text(
          'Rating',
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Text(
                  'Rate Your Session',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: hasImage ? NetworkImage(session.clientImage) : null,
                  child: hasImage
                      ? null
                      : const Icon(Icons.person, size: 50, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Text(
                  session.clientName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${session.sessionType} · ${session.formattedDate}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 24),
                Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () => controller.setRating(index + 1),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.star,
                          size: 40,
                          color: index < controller.rating.value
                              ? const Color(0xFFD4AF37)
                              : Colors.grey[300],
                        ),
                      ),
                    );
                  }),
                )),
                const SizedBox(height: 32),
                Obx(() => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildMoodIcon(0, '😊'),
                    const SizedBox(width: 24),
                    _buildMoodIcon(1, '😐'),
                    const SizedBox(width: 24),
                    _buildMoodIcon(2, '☹️'),
                  ],
                )),
                const SizedBox(height: 24),
                const Text(
                  'Leave a Review (Optional)',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller.reviewController,
                  decoration: InputDecoration(
                    hintText: 'How was your session?',
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: Obx(() => ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : controller.submitFeedback,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E293B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: controller.isSubmitting.value
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit Feedback',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMoodIcon(int index, String emoji) {
    return GestureDetector(
      onTap: () => controller.setMood(index),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: controller.selectedMood.value == index
              ? Colors.grey[300]
              : Colors.transparent,
          border: Border.all(
            color: Colors.grey[300]!,
            width: 2,
          ),
        ),
        child: Center(
          child: Text(
            emoji,
            style: const TextStyle(fontSize: 28),
          ),
        ),
      ),
    );
  }
}
