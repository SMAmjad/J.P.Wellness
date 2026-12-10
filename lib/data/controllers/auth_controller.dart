import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/services/auth_service.dart';
import '../../core/utils/custom_widgets.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void _error(String message) {
    showAppSnack(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
    );
  }

  Future<void> signInWithEmailPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty || passwordController.text.isEmpty) {
      _error('Please enter email and password');
      return;
    }

    try {
      isLoading.value = true;
      final result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: passwordController.text,
      );
      passwordController.clear();
      await AuthService.routeSignedInUser(result.user!);
    } catch (e) {
      _error(AuthService.messageFor(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      isLoading.value = true;
      final result = await AuthService.signInWithGoogle();
      await AuthService.routeSignedInUser(result.user!);
    } on SignInCancelled {
      // User closed the Google sheet.
    } catch (e) {
      _error(AuthService.messageFor(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signInWithApple() async {
    try {
      isLoading.value = true;
      final (result, _) = await AuthService.signInWithApple();
      await AuthService.routeSignedInUser(result.user!);
    } on SignInCancelled {
      // User closed the Apple sheet.
    } catch (e) {
      _error(AuthService.messageFor(e));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() => performLogout();

  Future<void> resetPassword() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      _error('Enter your email above, then tap "Forgot password" again');
      return;
    }

    try {
      await _auth.sendPasswordResetEmail(email: email);
      showAppSnack(
        'Email sent',
        'Check $email for a link to reset your password',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      _error(AuthService.messageFor(e));
    }
  }
}
