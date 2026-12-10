// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:geolocator/geolocator.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:jp_wellness/core/utils/custom_widgets.dart';
// import 'package:jp_wellness/data/controllers/user_controller.dart';
// import 'dart:io';
//
// import 'package:jp_wellness/ui/screens/login_screen.dart';
// import 'package:jp_wellness/ui/screens/therapist_related_screens/therapist_dashboard_screen.dart';
//
// // Therapist Signup Controller
// class TherapistSignupController extends GetxController {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   // final FirebaseStorage _storage = FirebaseStorage.instance;
//
//   // Text Controllers
//   final fullNameController = TextEditingController();
//   final emailController = TextEditingController();
//   final phoneController = TextEditingController();
//   final passwordController = TextEditingController();
//   final confirmPasswordController = TextEditingController();
//   final addressController = TextEditingController();
//   final serviceRadiusController = TextEditingController();
//   final yearsOfExperienceController = TextEditingController();
//
//   // Observables
//   final isLoading = false.obs;
//   final obscurePassword = true.obs;
//   final obscureConfirmPassword = true.obs;
//   final licenseFile = Rx<File?>(null);
//   final insuranceFile = Rx<File?>(null);
//   final selectedMassageTypes = <String>[].obs;
//   final latitude = Rx<double?>(null);
//   final longitude = Rx<double?>(null);
//
//   // Massage Types Options
//   final massageTypes = [
//     'Swedish Massage',
//     'Deep Tissue',
//     'Sports Massage',
//     'Thai Massage',
//     'Hot Stone',
//     'Aromatherapy',
//     'Reflexology',
//     'Prenatal Massage',
//     'Shiatsu',
//     'Trigger Point',
//   ];
//
//   @override
//   void onClose() {
//     fullNameController.dispose();
//     emailController.dispose();
//     phoneController.dispose();
//     passwordController.dispose();
//     confirmPasswordController.dispose();
//     addressController.dispose();
//     serviceRadiusController.dispose();
//     yearsOfExperienceController.dispose();
//     super.onClose();
//   }
//
//   void togglePasswordVisibility() {
//     obscurePassword.value = !obscurePassword.value;
//   }
//
//   void toggleConfirmPasswordVisibility() {
//     obscureConfirmPassword.value = !obscureConfirmPassword.value;
//   }
//
//   // Toggle massage type selection
//   void toggleMassageType(String type) {
//     if (selectedMassageTypes.contains(type)) {
//       selectedMassageTypes.remove(type);
//     } else {
//       selectedMassageTypes.add(type);
//     }
//   }
//
//   // Pick License File
//   Future<void> pickLicenseFile() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(
//        source: ImageSource.gallery,
//        maxWidth: 1000,
//        imageQuality: 55,
//      );
//
//       if (image != null) {
//         licenseFile.value = File(image.path);
//         showAppSnack(
//           'Success',
//           'License document selected',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.green,
//           colorText: Colors.white,
//         );
//       }
//     } catch (e) {
//       showAppSnack(
//         'Error',
//         'Failed to pick license file',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     }
//   }
//
//   // Pick Insurance File
//   Future<void> pickInsuranceFile() async {
//     try {
//       final ImagePicker picker = ImagePicker();
//       final XFile? image = await picker.pickImage(
//        source: ImageSource.gallery,
//        maxWidth: 1000,
//        imageQuality: 55,
//      );
//
//       if (image != null) {
//         insuranceFile.value = File(image.path);
//         showAppSnack(
//           'Success',
//           'Insurance document selected',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.green,
//           colorText: Colors.white,
//         );
//       }
//     } catch (e) {
//       showAppSnack(
//         'Error',
//         'Failed to pick insurance file',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     }
//   }
//
//   // Get Current Location
//   Future<void> getCurrentLocation() async {
//     try {
//       bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
//       if (!serviceEnabled) {
//         showAppSnack(
//           'Error',
//           'Location services are disabled',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white,
//         );
//         return;
//       }
//
//       LocationPermission permission = await Geolocator.checkPermission();
//       if (permission == LocationPermission.denied) {
//         permission = await Geolocator.requestPermission();
//         if (permission == LocationPermission.denied) {
//           showAppSnack(
//             'Error',
//             'Location permissions are denied',
//             snackPosition: SnackPosition.BOTTOM,
//             backgroundColor: Colors.red,
//             colorText: Colors.white,
//           );
//           return;
//         }
//       }
//
//       Position position = await Geolocator.getCurrentPosition();
//       latitude.value = position.latitude;
//       longitude.value = position.longitude;
//
//       // Get address from coordinates
//       List<Placemark> placemarks = await placemarkFromCoordinates(
//         position.latitude,
//         position.longitude,
//       );
//
//       if (placemarks.isNotEmpty) {
//         Placemark place = placemarks[0];
//         addressController.text =
//         '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}';
//       }
//
//       showAppSnack(
//         'Success',
//         'Location detected',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//       );
//     } catch (e) {
//       showAppSnack(
//         'Error',
//         'Failed to get location',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     }
//   }
//
//   // Upload file to Firebase Storage
//   // Future<String?> uploadFile(File file, String folder, String userId) async {
//   //   try {
//   //     String fileName = '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';
//   //     Reference ref = _storage.ref().child('$folder/$userId/$fileName');
//   //     UploadTask uploadTask = ref.putFile(file);
//   //     TaskSnapshot snapshot = await uploadTask;
//   //     String downloadUrl = await snapshot.ref.getDownloadURL();
//   //     return downloadUrl;
//   //   } catch (e) {
//   //     print('Error uploading file: $e');
//   //     return null;
//   //   }
//   // }
//
//   // Validation
//   String? validateEmail(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Email is required';
//     }
//     final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
//     if (!emailRegex.hasMatch(value)) {
//       return 'Please enter a valid email';
//     }
//     return null;
//   }
//
//   String? validatePhone(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Phone number is required';
//     }
//     final phoneRegex = RegExp(r'^\+?[\d\s-]{10,}$');
//     if (!phoneRegex.hasMatch(value)) {
//       return 'Please enter a valid phone number';
//     }
//     return null;
//   }
//
//   String? validatePassword(String? value) {
//     if (value == null || value.isEmpty) {
//       return 'Password is required';
//     }
//     if (value.length < 8) {
//       return 'Password must be at least 8 characters';
//     }
//     if (!value.contains(RegExp(r'[A-Z]'))) {
//       return 'Password must contain at least one uppercase letter';
//     }
//     if (!value.contains(RegExp(r'[a-z]'))) {
//       return 'Password must contain at least one lowercase letter';
//     }
//     if (!value.contains(RegExp(r'[0-9]'))) {
//       return 'Password must contain at least one number';
//     }
//     return null;
//   }
//
//   // Sign Up Therapist
//   Future<void> signUpTherapist() async {
//     // Validate fields
//     if (fullNameController.text.isEmpty) {
//       showAppSnack('Error', 'Full name is required',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     final emailError = validateEmail(emailController.text);
//     if (emailError != null) {
//       showAppSnack('Error', emailError,
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     final phoneError = validatePhone(phoneController.text);
//     if (phoneError != null) {
//       showAppSnack('Error', phoneError,
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     if (addressController.text.isEmpty) {
//       showAppSnack('Error', 'Address is required',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     if (serviceRadiusController.text.isEmpty) {
//       showAppSnack('Error', 'Service radius is required',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     if (yearsOfExperienceController.text.isEmpty) {
//       showAppSnack('Error', 'Years of experience is required',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     if (selectedMassageTypes.isEmpty) {
//       showAppSnack('Error', 'Please select at least one massage type',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     // if (licenseFile.value == null) {
//     //   showAppSnack('Error', 'Please upload license document',
//     //       snackPosition: SnackPosition.BOTTOM,
//     //       backgroundColor: Colors.red,
//     //       colorText: Colors.white);
//     //   return;
//     // }
//     //
//     // if (insuranceFile.value == null) {
//     //   showAppSnack('Error', 'Please upload insurance document',
//     //       snackPosition: SnackPosition.BOTTOM,
//     //       backgroundColor: Colors.red,
//     //       colorText: Colors.white);
//     //   return;
//     // }
//
//     final passwordError = validatePassword(passwordController.text);
//     if (passwordError != null) {
//       showAppSnack('Error', passwordError,
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     if (passwordController.text != confirmPasswordController.text) {
//       showAppSnack('Error', 'Passwords do not match',
//           snackPosition: SnackPosition.BOTTOM,
//           backgroundColor: Colors.red,
//           colorText: Colors.white);
//       return;
//     }
//
//     try {
//       isLoading.value = true;
//
//       // Create user in Firebase Auth
//       UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
//         email: emailController.text.trim(),
//         password: passwordController.text,
//       );
//
//       String userId = userCredential.user!.uid;
//
//       // Upload license and insurance files
//       // String? licenseUrl = await uploadFile(licenseFile.value!, 'licenses', userId);
//       // String? insuranceUrl = await uploadFile(insuranceFile.value!, 'insurance', userId);
//
//       // if (licenseUrl == null || insuranceUrl == null) {
//       //   throw Exception('Failed to upload documents');
//       // }
//
//       // Store therapist data in Firestore
//       await _firestore.collection('users').doc(userId).set({
//         'uid': userId,
//         'name': fullNameController.text.trim(),
//         'email': emailController.text.trim(),
//         'phone': phoneController.text.trim(),
//         'address': addressController.text.trim(),
//         'latitude': latitude.value,
//         'longitude': longitude.value,
//         'serviceRadius': double.parse(serviceRadiusController.text.trim()),
//         'yearsOfExperience': int.parse(yearsOfExperienceController.text.trim()),
//         'massageTypes': selectedMassageTypes.toList(),
//         // 'licenseUrl': licenseUrl,
//         // 'insuranceUrl': insuranceUrl,
//         'role': 'therapist',
//         'isApproved': false, // Pending admin approval
//         'isActive': true,
//         'rating': 0.0,
//         'totalBookings': 0,
//         'createdAt': FieldValue.serverTimestamp(),
//         'updatedAt': FieldValue.serverTimestamp(),
//       });
//
//       // Update display name
//       await userCredential.user!.updateDisplayName(fullNameController.text.trim());
//
//       showAppSnack(
//         'Success',
//         'Registration submitted! Your account will be reviewed by admin.',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//         duration: const Duration(seconds: 4),
//       );
//
//       final UserController userController = Get.find<UserController>();
//
//       userController.setUserData(name: fullNameController.text.toString(), role: 'therapist', uid: userId);
//
//       // Navigate to pending approval screen or login
//       navigate(TherapistDashboardScreen());
//       // Get.offAllNamed('/login');
//
//     } on FirebaseAuthException catch (e) {
//       print('Firebase Error ${e.message.toString()}');
//       String message = 'An error occurred';
//       if (e.code == 'weak-password') {
//         message = 'The password provided is too weak';
//       } else if (e.code == 'email-already-in-use') {
//         message = 'An account already exists with this email';
//       } else if (e.code == 'invalid-email') {
//         message = 'Invalid email address';
//       }
//       showAppSnack(
//         'Error',
//         message,
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     } catch (e) {
//       print('Error ${e.toString()}');
//       showAppSnack(
//         'Error',
//         'Failed to create account: ${e.toString()}',
//         snackPosition: SnackPosition.BOTTOM,
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:jp_wellness/data/controllers/user_controller.dart';
import 'dart:io';
import 'package:jp_wellness/core/utils/image_to_base64.dart';

import 'package:jp_wellness/ui/screens/therapist_related_screens/therapist_dashboard_screen.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

// Therapist Signup Controller
class TherapistSignupController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Text Controllers
  final fullNameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final addressController = TextEditingController();
  final serviceRadiusController = TextEditingController();
  final yearsOfExperienceController = TextEditingController();

  // Observables
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;
  final licenseFile = Rx<File?>(null);
  final insuranceFile = Rx<File?>(null);
  final selectedMassageTypes = <String>[].obs;
  final latitude = Rx<double?>(null);
  final longitude = Rx<double?>(null);

  // Pricing and Duration
  final pricingMap = <String, int>{}.obs; // duration (in minutes as string) -> price

  // Massage Types Options
  final massageTypes = [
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
  ];

  @override
  void onClose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    addressController.dispose();
    serviceRadiusController.dispose();
    yearsOfExperienceController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  // Toggle massage type selection
  void toggleMassageType(String type) {
    if (selectedMassageTypes.contains(type)) {
      selectedMassageTypes.remove(type);
    } else {
      selectedMassageTypes.add(type);
    }
  }

  // Add pricing entry
  void addPricing(String duration, int price) {
    pricingMap[duration] = price;
  }

  // Remove pricing entry
  void removePricing(String duration) {
    pricingMap.remove(duration);
  }

  // Update pricing entry
  void updatePricing(String oldDuration, String newDuration, int newPrice) {
    if (oldDuration != newDuration) {
      pricingMap.remove(oldDuration);
    }
    pricingMap[newDuration] = newPrice;
  }

  // Pick License File
  Future<void> pickLicenseFile() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        imageQuality: 55,
      );

      if (image != null) {
        licenseFile.value = File(image.path);
        showAppSnack(
          'Success',
          'License document selected',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to pick license file',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Pick Insurance File
  Future<void> pickInsuranceFile() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        imageQuality: 55,
      );

      if (image != null) {
        insuranceFile.value = File(image.path);
        showAppSnack(
          'Success',
          'Insurance document selected',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to pick insurance file',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Get Current Location
  Future<void> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        showAppSnack(
          'Error',
          'Location services are disabled',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          showAppSnack(
            'Error',
            'Location permissions are denied',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: Colors.white,
          );
          return;
        }
      }

      Position position = await Geolocator.getCurrentPosition();
      latitude.value = position.latitude;
      longitude.value = position.longitude;

      // Get address from coordinates
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        addressController.text =
        '${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.postalCode}';
      }

      showAppSnack(
        'Success',
        'Location detected',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to get location',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Validation
  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    final phoneRegex = RegExp(r'^\+?[\d\s-]{10,}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 8) {
      return 'Password must be at least 8 characters';
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain at least one uppercase letter';
    }
    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain at least one lowercase letter';
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain at least one number';
    }
    return null;
  }

  // Sign Up Therapist
  Future<void> signUpTherapist() async {
    // Validate fields
    if (fullNameController.text.isEmpty) {
      showAppSnack('Error', 'Full name is required',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    final emailError = validateEmail(emailController.text);
    if (emailError != null) {
      showAppSnack('Error', emailError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    final phoneError = validatePhone(phoneController.text);
    if (phoneError != null) {
      showAppSnack('Error', phoneError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    if (addressController.text.isEmpty) {
      showAppSnack('Error', 'Address is required',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    if (double.tryParse(serviceRadiusController.text.trim()) == null) {
      showAppSnack('Error', 'Enter the service radius as a number (e.g. 10)',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    if (int.tryParse(yearsOfExperienceController.text.trim()) == null) {
      showAppSnack('Error', 'Enter years of experience as a whole number (e.g. 5)',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    if (selectedMassageTypes.isEmpty) {
      showAppSnack('Error', 'Please select at least one massage type',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    if (pricingMap.isEmpty) {
      showAppSnack('Error', 'Please add at least one pricing option',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    final passwordError = validatePassword(passwordController.text);
    if (passwordError != null) {
      showAppSnack('Error', passwordError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    if (passwordController.text != confirmPasswordController.text) {
      showAppSnack('Error', 'Passwords do not match',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }

    try {
      isLoading.value = true;

      // Create user in Firebase Auth
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      String userId = userCredential.user!.uid;

      // Store therapist data in Firestore
      await _firestore.collection('users').doc(userId).set({
        'uid': userId,
        'name': fullNameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'address': addressController.text.trim(),
        'latitude': latitude.value,
        'longitude': longitude.value,
        'serviceRadius': double.parse(serviceRadiusController.text.trim()),
        'yearsOfExperience': int.parse(yearsOfExperienceController.text.trim()),
        'massageTypes': selectedMassageTypes.toList(),
        'pricing': Map<String, dynamic>.from(pricingMap),
        'role': 'therapist',
        'isApproved': false, // Pending admin approval
        'isActive': true,
        'rating': 0.0,
        'totalBookings': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update display name
      await userCredential.user!.updateDisplayName(fullNameController.text.trim());

      // License/insurance photos for the admin to review. Kept in their own
      // collection (compressed, base64) so the users documents stay small.
      if (licenseFile.value != null || insuranceFile.value != null) {
        try {
          await _firestore.collection('therapist_documents').doc(userId).set({
            'therapistId': userId,
            if (licenseFile.value != null)
              'license': await convertImageToBase64(licenseFile.value!),
            if (insuranceFile.value != null)
              'insurance': await convertImageToBase64(insuranceFile.value!),
            'uploadedAt': FieldValue.serverTimestamp(),
          });
        } catch (e) {
          showAppSnack(
            'Documents not saved',
            'Your account was created, but the license/insurance photos '
                'could not be uploaded. Please contact support.',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }

      showAppSnack(
        'Success',
        'Registration submitted! Your account will be reviewed by admin.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );

      final UserController userController = Get.find<UserController>();

      userController.setUserData(name: fullNameController.text.toString(), role: 'therapist', uid: userId);

      // Navigate to pending approval screen or login
      Get.offAll(() => TherapistDashboardScreen());

    } on FirebaseAuthException catch (e) {
      print('Firebase Error ${e.message.toString()}');
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists with this email';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address';
      }
      showAppSnack(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
      print('Error ${e.toString()}');
      showAppSnack(
        'Error',
        'Failed to create account: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
