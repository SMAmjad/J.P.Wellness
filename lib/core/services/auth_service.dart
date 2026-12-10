import 'dart:convert';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../data/controllers/user_controller.dart';
import '../../ui/screens/client_related_screens/client_home_screen.dart';
import '../../ui/screens/role_selection/role_selection_screen.dart';
import '../../ui/screens/therapist_related_screens/therapist_dashboard_screen.dart';
import '../admin/view/admin_view.dart';
import 'firebase_service.dart';
import 'notification_service.dart';

/// OAuth "Web client" ID from Firebase console → Authentication → Sign-in
/// method → Google → Web SDK configuration. Android needs it for Google
/// sign-in.
const String kGoogleServerClientId =
    '385210906199-krl95gokesdqvfq1n4hsejpt51e7nglj.apps.googleusercontent.com';

/// Thrown when the user closes the Google/Apple sheet without signing in.
class SignInCancelled implements Exception {}

/// Sign-in helpers shared by the login and sign-up screens, plus the single
/// place that decides which screen a signed-in user lands on.
class AuthService {
  AuthService._();

  static bool _googleReady = false;

  /// Must run once before any Google sign-in (google_sign_in 7.x).
  static Future<void> initGoogle() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: kGoogleServerClientId.isEmpty ? null : kGoogleServerClientId,
    );
    _googleReady = true;
  }

  static Future<UserCredential> signInWithGoogle() async {
    await initGoogle();
    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) throw SignInCancelled();
      rethrow;
    }
    final idToken = account.authentication.idToken;
    final credential = GoogleAuthProvider.credential(idToken: idToken);
    return FirebaseAuth.instance.signInWithCredential(credential);
  }

  /// Apple sign-in with the nonce Firebase requires. Apple only shares the
  /// user's name on the very first sign-in, so it is returned for storing.
  static Future<(UserCredential, String)> signInWithApple() async {
    final rawNonce = _randomNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();

    final AuthorizationCredentialAppleID apple;
    try {
      apple = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) throw SignInCancelled();
      rethrow;
    }

    final credential = OAuthProvider('apple.com').credential(
      idToken: apple.identityToken,
      rawNonce: rawNonce,
      accessToken: apple.authorizationCode,
    );
    final result = await FirebaseAuth.instance.signInWithCredential(credential);
    final name = [apple.givenName, apple.familyName]
        .whereType<String>()
        .where((p) => p.isNotEmpty)
        .join(' ');
    if (name.isNotEmpty && (result.user?.displayName ?? '').isEmpty) {
      await result.user?.updateDisplayName(name);
    }
    return (result, name);
  }

  static String _randomNonce([int length = 32]) {
    const chars = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
  }

  /// Creates `users/{uid}` as a client the first time a social sign-in is
  /// used from the client sign-up screen. Existing accounts are left alone.
  static Future<void> ensureClientDoc(User user, {String name = ''}) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    if ((await ref.get()).exists) return;
    await ref.set({
      'uid': user.uid,
      'name': name.isNotEmpty ? name : (user.displayName ?? ''),
      'email': user.email ?? '',
      'phone': user.phoneNumber ?? '',
      'role': 'client',
      'profileImage': user.photoURL ?? '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'isActive': true,
    });
  }

  /// Sends a signed-in user to the right home screen: admins to the admin
  /// dashboard, clients and therapists to theirs, and anyone without a
  /// profile yet to role selection.
  static Future<void> routeSignedInUser(User user) async {
    final userController = Get.find<UserController>();

    final isAdmin = await Get.find<FirebaseAdminService>().isAdmin(user.email ?? '');
    if (isAdmin) {
      userController.setUserData(name: user.displayName ?? 'Admin', role: 'admin', uid: user.uid);
      Get.offAll(() => DashboardView());
      return;
    }

    final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final data = doc.data();
    if (data == null) {
      Get.offAll(() => const RoleSelectionScreen());
      return;
    }

    final role = (data['role'] ?? '') as String;
    userController.setUserData(
      name: (data['name'] as String?)?.isNotEmpty == true ? data['name'] : 'User',
      role: role,
      uid: user.uid,
    );
    if (role == 'client' || role == 'therapist') {
      // Not awaited: notifications must never hold up reaching the home screen.
      Get.find<NotificationService>().start(user.uid);
    }

    switch (role) {
      case 'client':
        Get.offAll(() => ClientHomeScreenOne());
      case 'therapist':
        Get.offAll(() => TherapistDashboardScreen());
      case 'admin':
        Get.offAll(() => DashboardView());
      default:
        Get.offAll(() => const RoleSelectionScreen());
    }
  }

  /// Human-readable message for Firebase Auth errors.
  static String messageFor(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
        case 'INVALID_LOGIN_CREDENTIALS':
          return 'Incorrect email or password';
        case 'invalid-email':
          return 'Invalid email address';
        case 'user-disabled':
          return 'This account has been disabled';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later';
        case 'network-request-failed':
          return 'No internet connection';
        case 'email-already-in-use':
          return 'An account already exists with this email';
        case 'weak-password':
          return 'The password provided is too weak';
        case 'account-exists-with-different-credential':
          return 'This email is already registered with another sign-in method';
        case 'operation-not-allowed':
          return 'This sign-in method is not enabled. Please contact support';
      }
      return error.message ?? 'Something went wrong. Please try again';
    }
    if (error is GoogleSignInException) {
      debugPrint('Google sign-in error: ${error.code} ${error.description}');
      return 'Google sign-in is not available right now';
    }
    debugPrint('Sign-in error: $error');
    return 'Something went wrong. Please try again';
  }
}
