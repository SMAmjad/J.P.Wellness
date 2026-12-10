
// Home Controller
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_home_screen.dart';

import '../../core/models/data_models.dart';
import '../../ui/screens/therapist_related_screens/therapist_list_screen.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class ClientHomeController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxString selectedMassageType = ''.obs;

  /// Free-text search from the home screen; filters the therapist list by
  /// name or massage type.
  final RxString searchQuery = ''.obs;

  void search(String text) {
    searchQuery.value = text.trim();
    selectedMassageType.value = '';
    Get.to(() => TherapistListScreen());
  }
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final RxInt selectedDuration = 60.obs; // in minutes

  final RxList<TherapistProfile> featuredTherapists = <TherapistProfile>[].obs;
  final RxBool isLoadingFeatured = false.obs;

  final List<MassageType> massageTypes = [
    MassageType(name: 'Swedish', icon: Icons.spa),
    MassageType(name: 'Deep Tissue', icon: Icons.fitness_center),
    MassageType(name: 'Prenatal', icon: Icons.pregnant_woman),
    MassageType(name: 'Couples', icon: Icons.people),
    MassageType(name: 'Reflexology', icon: Icons.accessibility_new),
    MassageType(name: 'Lymphatic', icon: Icons.water_drop),
  ];

  final List<int> durations = [60, 90, 120];

  @override
  void onInit() {
    super.onInit();
    loadClientName();
    loadFeaturedTherapists();
  }

  @override
  void onReady() {
    super.onReady();
    loadFeaturedTherapists();
  }

  void loadClientName() {
    // Replace with actual Firebase Auth user data
  }

  Future<void> loadFeaturedTherapists() async {
    try {
      print('loadFeaturedTherapist called');
      isLoadingFeatured.value = true;
      QuerySnapshot snapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'therapist')
          .where('isApproved', isEqualTo: true)
          .where('isActive', isEqualTo: true)
          .limit(5)
          .get();

      featuredTherapists.value = snapshot.docs
          .map((doc) => TherapistProfile.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('Error loading featured therapists: $e');
    } finally {
      isLoadingFeatured.value = false;
    }
  }

  void selectMassageType(String type) {
    selectedMassageType.value = type;
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
  }

  void selectDuration(int duration) {
    selectedDuration.value = duration;
  }

  void findTherapist() {
    searchQuery.value = '';
    if (selectedMassageType.value.isEmpty) {
      showAppSnack('Error', 'Please select a massage type');
      return;
    }
    if (selectedDate.value == null) {
      showAppSnack('Error', 'Please choose a date');
      return;
    }

    Get.to(() => TherapistListScreen());
  }

  void quickBook() {
    // // Set default values and navigate
    // if (selectedMassageType.value.isEmpty) {
    //   selectedMassageType.value = 'Swedish';
    // }
    // if (selectedDate.value == null) {
    //   selectedDate.value = DateTime.now();
    // }
    // Get.to(() => TherapistListScreen());
    Get.to(() => ClientHomeScreenTwo());
  }
}