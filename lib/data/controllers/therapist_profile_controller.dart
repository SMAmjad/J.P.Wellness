
// Controller
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:get/get.dart';
// import 'package:get/get_core/src/get_main.dart';
// import 'package:get/get_navigation/src/snackbar/snackbar.dart';
// import 'package:get/get_rx/src/rx_types/rx_types.dart';
// import 'package:get/get_state_manager/src/simple/get_controllers.dart';
// import 'package:flutter/material.dart';
// import '../../core/models/data_models.dart';
//
// class TherapistProfileController extends GetxController {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//
//   final Rx<TherapistProfile?> profile = Rx<TherapistProfile?>(null);
//   final RxBool isLoading = false.obs;
//   final RxBool isSaving = false.obs;
//
//   final nameController = TextEditingController();
//   final bioController = TextEditingController();
//   final yearsController = TextEditingController();
//   final radiusController = TextEditingController();
//   final phoneController = TextEditingController();
//   final addressController = TextEditingController();
//
//   final RxList<String> selectedMassageTypes = <String>[].obs;
//   final RxList<String> availableMassageTypes = <String>[
//     'Swedish Massage',
//     'Deep Tissue',
//     'Prenatal',
//     'Reflexology',
//     'Couples',
//     'Hot Stone',
//     'Sports Massage',
//     'Thai Massage'
//   ].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     fetchProfile();
//   }
//
//   @override
//   void onClose() {
//     nameController.dispose();
//     bioController.dispose();
//     yearsController.dispose();
//     radiusController.dispose();
//     phoneController.dispose();
//     addressController.dispose();
//     super.onClose();
//   }
//
//   Future<void> fetchProfile() async {
//     try {
//       isLoading.value = true;
//
//       // Get the current user's UID (replace with your auth logic)
//       String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
//
//       DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();
//
//       if (doc.exists) {
//         profile.value = TherapistProfile.fromFirestore(doc);
//         populateFields();
//       }
//     } catch (e) {
//       print(e.toString());
//       showAppSnack(
//         'Error',
//         'Failed to load profile: ${e.toString()}',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   void populateFields() {
//     if (profile.value != null) {
//       nameController.text = profile.value!.name;
//       bioController.text = profile.value!.bio;
//       yearsController.text = profile.value!.yearsOfExperience.toString();
//       radiusController.text = profile.value!.serviceRadius.toString();
//       phoneController.text = profile.value!.phone;
//       addressController.text = profile.value!.address;
//       selectedMassageTypes.value = List.from(profile.value!.massageTypes);
//     }
//   }
//
//   void toggleMassageType(String type) {
//     if (selectedMassageTypes.contains(type)) {
//       selectedMassageTypes.remove(type);
//     } else {
//       selectedMassageTypes.add(type);
//     }
//   }
//
//   Future<void> updateProfile() async {
//     if (!validateForm()) return;
//
//     try {
//       isSaving.value = true;
//
//       final updatedProfile = TherapistProfile(
//         uid: profile.value!.uid,
//         name: nameController.text.trim(),
//         email: profile.value!.email,
//         phone: phoneController.text.trim(),
//         address: addressController.text.trim(),
//         bio: bioController.text.trim(),
//         yearsOfExperience: yearsController.text.trim(),
//         serviceRadius: radiusController.text.trim(),
//         massageTypes: selectedMassageTypes.toList(),
//         isActive: profile.value!.isActive,
//         isApproved: profile.value!.isApproved,
//         latitude: profile.value!.latitude,
//         longitude: profile.value!.longitude,
//         rating: profile.value!.rating,
//         totalBookings: profile.value!.totalBookings,
//         role: profile.value!.role,
//         createdAt: profile.value!.createdAt,
//       );
//
//       await _firestore.collection('users').doc(profile.value!.uid).update(updatedProfile.toMap());
//
//       profile.value = updatedProfile;
//
//       showAppSnack(
//         'Success',
//         'Profile updated successfully',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//       );
//     } catch (e) {
//       showAppSnack(
//         'Error',
//         'Failed to update profile: ${e.toString()}',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     } finally {
//       isSaving.value = false;
//     }
//   }
//
//   bool validateForm() {
//     if (nameController.text.trim().isEmpty) {
//       showAppSnack('Validation Error', 'Name is required');
//       return false;
//     }
//     if (bioController.text.trim().isEmpty) {
//       showAppSnack('Validation Error', 'Bio is required');
//       return false;
//     }
//     if (yearsController.text.trim().isEmpty || int.tryParse(yearsController.text) == null) {
//       showAppSnack('Validation Error', 'Valid years of experience is required');
//       return false;
//     }
//     if (radiusController.text.trim().isEmpty || int.tryParse(radiusController.text) == null) {
//       showAppSnack('Validation Error', 'Valid service radius is required');
//       return false;
//     }
//     if (selectedMassageTypes.isEmpty) {
//       showAppSnack('Validation Error', 'Select at least one massage type');
//       return false;
//     }
//     return true;
//   }
// }

// Controller
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../core/models/data_models.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class TherapistProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<TherapistProfile?> profile = Rx<TherapistProfile?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final yearsController = TextEditingController();
  final radiusController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  final RxList<String> selectedMassageTypes = <String>[].obs;
  final RxList<String> availableMassageTypes = <String>[
    'Swedish Massage',
    'Deep Tissue',
    'Prenatal',
    'Reflexology',
    'Couples',
    'Hot Stone',
    'Sports Massage',
    'Thai Massage',
    'Aromatherapy',
    'Shiatsu',
    'Trigger Point',
  ].obs;

  // Pricing Map
  final pricingMap = <String, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    bioController.dispose();
    yearsController.dispose();
    radiusController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;

      // Get the current user's UID
      String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

      DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        profile.value = TherapistProfile.fromFirestore(doc);
        populateFields();
      }
    } catch (e) {
      print(e.toString());
      showAppSnack(
        'Error',
        'Failed to load profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void populateFields() {
    if (profile.value != null) {
      nameController.text = profile.value!.name;
      bioController.text = profile.value!.bio;
      yearsController.text = profile.value!.yearsOfExperience.toString();
      radiusController.text = profile.value!.serviceRadius.toString();
      phoneController.text = profile.value!.phone;
      addressController.text = profile.value!.address;
      selectedMassageTypes.value = List.from(profile.value!.massageTypes);
      pricingMap.value = Map<String, int>.from(profile.value!.pricing);
    }
  }

  void toggleMassageType(String type) {
    if (selectedMassageTypes.contains(type)) {
      selectedMassageTypes.remove(type);
    } else {
      selectedMassageTypes.add(type);
    }
  }

  // Pricing Management
  void addPricing(String duration, int price) {
    pricingMap[duration] = price;
  }

  void removePricing(String duration) {
    pricingMap.remove(duration);
  }

  void updatePricing(String oldDuration, String newDuration, int newPrice) {
    if (oldDuration != newDuration) {
      pricingMap.remove(oldDuration);
    }
    pricingMap[newDuration] = newPrice;
  }

  Future<void> updateProfile() async {
    if (!validateForm()) return;

    try {
      isSaving.value = true;

      final updatedProfile = TherapistProfile(
        uid: profile.value!.uid,
        name: nameController.text.trim(),
        email: profile.value!.email,
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        bio: bioController.text.trim(),
        yearsOfExperience: yearsController.text.trim(),
        serviceRadius: radiusController.text.trim(),
        massageTypes: selectedMassageTypes.toList(),
        pricing: Map<String, int>.from(pricingMap),
        isActive: profile.value!.isActive,
        isApproved: profile.value!.isApproved,
        latitude: profile.value!.latitude,
        longitude: profile.value!.longitude,
        rating: profile.value!.rating,
        totalBookings: profile.value!.totalBookings,
        role: profile.value!.role,
        createdAt: profile.value!.createdAt,
      );

      await _firestore.collection('users').doc(profile.value!.uid).update(updatedProfile.toMap());

      profile.value = updatedProfile;

      showAppSnack(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to update profile: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  bool validateForm() {
    if (nameController.text.trim().isEmpty) {
      showAppSnack('Validation Error', 'Name is required');
      return false;
    }
    if (bioController.text.trim().isEmpty) {
      showAppSnack('Validation Error', 'Bio is required');
      return false;
    }
    if (yearsController.text.trim().isEmpty || int.tryParse(yearsController.text) == null) {
      showAppSnack('Validation Error', 'Valid years of experience is required');
      return false;
    }
    if (radiusController.text.trim().isEmpty || int.tryParse(radiusController.text) == null) {
      showAppSnack('Validation Error', 'Valid service radius is required');
      return false;
    }
    if (selectedMassageTypes.isEmpty) {
      showAppSnack('Validation Error', 'Select at least one massage type');
      return false;
    }
    if (pricingMap.isEmpty) {
      showAppSnack('Validation Error', 'Add at least one pricing option');
      return false;
    }
    return true;
  }
}