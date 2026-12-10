import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/snackbar/snackbar.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:jp_wellness/data/controllers/user_controller.dart';

import '../../core/models/data_models.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class ClientProfileController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<ClientProfile?> profile = Rx<ClientProfile?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  final RxBool notificationsEnabled = true.obs;
  final RxString selectedLanguage = 'English'.obs;

  final List<String> availableLanguages = [
    'English',
    'Spanish',
    'French',
    'German',
    'Chinese',
    'Japanese',
  ];

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.onClose();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;

      // Replace with actual Firebase Auth current user ID
      final FirebaseAuth _auth = FirebaseAuth.instance;
      User? currentUser = _auth.currentUser;
      String userId = currentUser!.uid; // Example UID

      DocumentSnapshot doc = await _firestore.collection('users').doc(userId).get();

      if (doc.exists) {
        profile.value = ClientProfile.fromFirestore(doc);
        populateFields();
      } else {
        // Create a default profile if doesn't exist
        profile.value = ClientProfile(
          uid: userId,
          name: currentUser.displayName ?? '',
          email: currentUser.email ?? '',
          phone: '',
          address: '',
          savedAddresses: [],
          paymentMethods: [],
          notificationsEnabled: true,
          language: 'English',
          role: 'client',
        );
        populateFields();
      }
    } catch (e) {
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
      emailController.text = profile.value!.email;
      phoneController.text = profile.value!.phone;
      addressController.text = profile.value!.address;
      notificationsEnabled.value = profile.value!.notificationsEnabled;
      selectedLanguage.value = profile.value!.language;
    }
  }

  void toggleNotifications(bool value) {
    notificationsEnabled.value = value;
  }

  /// Saves just the notifications switch (no navigation, unlike updateProfile).
  Future<void> setNotifications(bool value) async {
    final uid = profile.value?.uid;
    if (uid == null) return;
    final previous = notificationsEnabled.value;
    notificationsEnabled.value = value;
    try {
      await _firestore.collection('users').doc(uid).update({
        'notificationsEnabled': value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      profile.value!.notificationsEnabled = value;
    } catch (e) {
      notificationsEnabled.value = previous;
      showAppSnack('Error', 'Could not update notification settings',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  List<String> get savedAddresses => profile.value?.savedAddresses ?? [];

  Future<void> addAddress(String address) async {
    final value = address.trim();
    final uid = profile.value?.uid;
    if (uid == null || value.isEmpty) return;
    if (savedAddresses.contains(value)) {
      showAppSnack('Already saved', 'This address is already in your list',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }
    try {
      await _firestore.collection('users').doc(uid).update({
        'savedAddresses': FieldValue.arrayUnion([value]),
      });
      profile.value!.savedAddresses = [...savedAddresses, value];
      profile.refresh();
    } catch (e) {
      showAppSnack('Error', 'Could not save the address',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> removeAddress(String address) async {
    final uid = profile.value?.uid;
    if (uid == null) return;
    try {
      await _firestore.collection('users').doc(uid).update({
        'savedAddresses': FieldValue.arrayRemove([address]),
      });
      profile.value!.savedAddresses =
          savedAddresses.where((a) => a != address).toList();
      profile.refresh();
    } catch (e) {
      showAppSnack('Error', 'Could not remove the address',
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  /// Changes the password of an email/password account after confirming the
  /// current one. Returns an error message, or null on success.
  Future<String?> changePassword(String current, String next) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null) return 'You are not signed in';
    final usesPassword = user.providerData.any((p) => p.providerId == 'password');
    if (!usesPassword) {
      return 'You signed in with Google or Apple, so there is no app password to change';
    }
    if (next.length < 8 ||
        !next.contains(RegExp(r'[A-Z]')) ||
        !next.contains(RegExp(r'[a-z]')) ||
        !next.contains(RegExp(r'[0-9]'))) {
      return 'New password needs 8+ characters with upper and lower case letters and a number';
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: user.email!, password: current),
      );
      await user.updatePassword(next);
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return 'Current password is incorrect';
      }
      return e.message ?? 'Could not change password';
    } catch (_) {
      return 'Could not change password';
    }
  }

  void selectLanguage(String language) {
    selectedLanguage.value = language;
  }

  Future<void> updateProfile(BuildContext context) async {
    if (!validateForm()) return;

    try {
      isSaving.value = true;

      final updatedProfile = ClientProfile(
        uid: profile.value!.uid,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        address: addressController.text.trim(),
        profileImage: profile.value!.profileImage,
        savedAddresses: profile.value!.savedAddresses,
        paymentMethods: profile.value!.paymentMethods,
        notificationsEnabled: notificationsEnabled.value,
        language: selectedLanguage.value,
        role: profile.value!.role,
        createdAt: profile.value!.createdAt,
      );

      await _firestore.collection('users').doc(profile.value!.uid).update(updatedProfile.toMap());

      profile.value = updatedProfile;

      final UserController userController = Get.find<UserController>();

      userController.setUserData(name: nameController.text.toString(), role: 'client', uid: profile.value!.uid);

      showAppSnack(
        'Success',
        'Profile updated successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.back(); // Return to profile screen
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
    if (emailController.text.trim().isEmpty) {
      showAppSnack('Validation Error', 'Email is required');
      return false;
    }
    if (!GetUtils.isEmail(emailController.text.trim())) {
      showAppSnack('Validation Error', 'Please enter a valid email');
      return false;
    }
    return true;
  }
}