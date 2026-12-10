


import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jp_wellness/core/services/auth_service.dart';
import 'package:jp_wellness/data/controllers/user_controller.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_home_screen.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';


// Client Signup Controller
class ClientSignupController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  // Text Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  // Observables
  final isLoading = false.obs;
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;


  /// Main sign-in method: tries `authenticate()` when supported else falls back to `signIn()`.
  // Future<void> signInWithGoogle() async {
  //   try {
  //     isLoading.value = true;
  //
  //     // Decide which sign-in method to invoke
  //     GoogleSignInAccount? googleUser;
  //
  //     if (await _googleSignIn.supportsAuthenticate()) {
  //       // Platforms that support authenticate(): use it (may provide a more integrated flow)
  //       try {
  //         googleUser = await _googleSignIn.authenticate();
  //       } catch (e) {
  //         // authenticate can throw; optionally fallback to signIn()
  //         debugPrint('authenticate() failed, falling back to signIn(): $e');
  //         googleUser = await _googleSignIn.signIn();
  //       }
  //     } else {
  //       // Fallback — user-initiated sign in (mobile typical)
  //       googleUser = await _googleSignIn.signIn();
  //     }
  //
  //     if (googleUser == null) {
  //       // User cancelled or sign in failed
  //       isLoading.value = false;
  //       return;
  //     }
  //
  //     // Get tokens via the authentication getter (present in mobile implementations)
  //     final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
  //
  //     final String? idToken = googleAuth.idToken;
  //     final String? accessToken = googleAuth.accessToken;
  //
  //     if (idToken == null) {
  //       throw Exception('Missing Google idToken');
  //     }
  //
  //     // Create Firebase credential and sign in
  //     final OAuthCredential credential = GoogleAuthProvider.credential(
  //       idToken: idToken,
  //       accessToken: accessToken,
  //     );
  //
  //     final UserCredential userCredential =
  //     await _auth.signInWithCredential(credential);
  //
  //     // Ensure user doc exists in Firestore
  //     final DocumentReference userRef =
  //     _firestore.collection('users').doc(userCredential.user!.uid);
  //
  //     final DocumentSnapshot userDoc = await userRef.get();
  //
  //     if (!userDoc.exists) {
  //       await userRef.set({
  //         'uid': userCredential.user!.uid,
  //         'name': userCredential.user!.displayName ?? '',
  //         'email': userCredential.user!.email ?? '',
  //         'phone': userCredential.user!.phoneNumber ?? '',
  //         'role': 'client',
  //         'createdAt': FieldValue.serverTimestamp(),
  //         'updatedAt': FieldValue.serverTimestamp(),
  //         'isActive': true,
  //         'photoURL': userCredential.user!.photoURL,
  //       });
  //     }
  //
  //     showAppSnack(
  //       'Success',
  //       'Signed in with Google successfully.',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.green,
  //       colorText: Colors.white,
  //     );
  //
  //     // navigate if needed: Get.offAll(() => HomeScreen());
  //
  //   } catch (e, st) {
  //     debugPrint('Google Sign in Error: $e\n$st');
  //     showAppSnack(
  //       'Error',
  //       'Google sign in failed: ${e.toString()}',
  //       snackPosition: SnackPosition.BOTTOM,
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPassword.value = !obscureConfirmPassword.value;
  }

  // Validation
  String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }
    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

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

  String? validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != passwordController.text) {
      return 'Passwords do not match';
    }
    return null;
  }

  // Sign Up with Email and Password
  Future<void> signUpWithEmail() async {
    // Validate all fields
    final nameError = validateName(nameController.text);
    final emailError = validateEmail(emailController.text);
    final phoneError = validatePhone(phoneController.text);
    final passwordError = validatePassword(passwordController.text);
    final confirmPasswordError = validateConfirmPassword(confirmPasswordController.text);

    if (nameError != null) {
      showAppSnack('Error', nameError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }
    if (emailError != null) {
      showAppSnack('Error', emailError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }
    if (phoneError != null) {
      showAppSnack('Error', phoneError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }
    if (passwordError != null) {
      showAppSnack('Error', passwordError,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white);
      return;
    }
    if (confirmPasswordError != null) {
      showAppSnack('Error', confirmPasswordError,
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

      // Store user data in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'uid': userCredential.user!.uid,
        'name': nameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'role': 'client',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      // Update display name
      await userCredential.user!.updateDisplayName(nameController.text.trim());

      showAppSnack(
        'Success',
        'Account created successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      final UserController userController = Get.find<UserController>();

      userController.setUserData(name: nameController.text.toString(), role: 'client', uid: userCredential.user!.uid);

      // Navigate to home screen
      Get.offAll(() => ClientHomeScreenOne());
      // Get.offAll(() => ClientHomeScreen());

    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'The password provided is too weak';
      } else if (e.code == 'email-already-in-use') {
        message = 'An account already exists with this email';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email address';
      } else if (e.code == 'operation-not-allowed') {
        message = 'Operation not allowed. Please contact support';
      }
      showAppSnack(
        'Error',
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } catch (e) {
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

  // Google Sign In
  Future<void> signUpWithGoogle() async {
    try {
      isLoading.value = true;
      final result = await AuthService.signInWithGoogle();
      await AuthService.ensureClientDoc(result.user!);
      await AuthService.routeSignedInUser(result.user!);
    } on SignInCancelled {
      // User closed the Google sheet.
    } catch (e) {
      showAppSnack(
        'Error',
        AuthService.messageFor(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signUpWithApple() async {
    try {
      isLoading.value = true;
      final (result, name) = await AuthService.signInWithApple();
      await AuthService.ensureClientDoc(result.user!, name: name);
      await AuthService.routeSignedInUser(result.user!);
    } on SignInCancelled {
      // User closed the Apple sheet.
    } catch (e) {
      showAppSnack(
        'Error',
        AuthService.messageFor(e),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  // Navigate to login
  void navigateToLogin() {

    Get.back();
  }
}
