
// Therapist List Controller
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:jp_wellness/data/controllers/user_controller.dart';

import '../../core/models/data_models.dart';
import 'client_home_controller.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class TherapistListController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ClientHomeController homeController = Get.find<ClientHomeController>();

  final RxList<TherapistProfile> therapists = <TherapistProfile>[].obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    searchTherapists();
  }

  Future<void> searchTherapists() async {
    try {
      isLoading.value = true;

      String massageType = homeController.selectedMassageType.value;

      Query query = _firestore
          .collection('users')
          .where('role', isEqualTo: 'therapist')
          .where('isApproved', isEqualTo: true)
          .where('isActive', isEqualTo: true);
      if (massageType.isNotEmpty) {
        query = query.where('massageTypes', arrayContains: massageType);
      }
      QuerySnapshot snapshot = await query.get();

      final search = homeController.searchQuery.value.toLowerCase();
      therapists.value = snapshot.docs
          .map((doc) => TherapistProfile.fromFirestore(doc))
          .where((t) =>
              search.isEmpty ||
              t.name.toLowerCase().contains(search) ||
              t.massageTypes.any((m) => m.toLowerCase().contains(search)))
          .toList();

      // Sort by rating
      therapists.sort((a, b) => b.rating.compareTo(a.rating));
    } catch (e) {
      showAppSnack('Error', 'Failed to load therapists: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  void bookTherapist(TherapistProfile therapist) {
    // Navigate to booking confirmation or create booking
    Get.dialog(
      AlertDialog(
        title: const Text('Confirm Booking'),
        content: Text(
          'Book ${therapist.name} for ${homeController.selectedMassageType.value} massage\n'
              'Date: ${DateFormat('MMM dd, yyyy').format(homeController.selectedDate.value!)}\n'
              'Duration: ${homeController.selectedDuration.value} minutes',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              createBooking(therapist);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A5F),
            ),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> createBooking(TherapistProfile therapist) async {
    final UserController userController = Get.find<UserController>();
    String clientName = userController.userName.value;
    String clientId = userController.userUid.value;

    try {
      await _firestore.collection('bookings').add({
        'therapistId': therapist.uid,
        'therapistName': therapist.name,
        'clientId': clientId, // Replace with actual user ID
        'clientName': clientName,
        // 'clientId': 'current_user_id', // Replace with actual user ID
        // 'clientName': homeController.clientName.value,
        'massageType': homeController.selectedMassageType.value,
        'date': homeController.selectedDate.value,
        'duration': homeController.selectedDuration.value,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      print('create Booking');

      showAppSnack(
        'Success',
        'Booking request sent to ${therapist.name}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.back(); // Return to home screen
    } catch (e) {
      print(e.toString());
      showAppSnack('Error', 'Failed to create booking: ${e.toString()}');
    }
  }
}