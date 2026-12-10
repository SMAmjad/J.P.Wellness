
import 'dart:io';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:jp_wellness/ui/screens/login_screen.dart';

import 'package:google_sign_in/google_sign_in.dart';

import '../services/notification_service.dart';

import '../../data/controllers/client_home_controller.dart';
import '../../data/controllers/client_profile_controller.dart';
import '../../data/controllers/client_session_controller.dart';
import '../../data/controllers/feedback_controller.dart';
import '../../data/controllers/therapist_availability_controller.dart';
import '../../data/controllers/therapist_profile_controller.dart';
import '../../data/controllers/therapist_session_controller.dart';
import '../../data/controllers/user_controller.dart';
import '../../ui/screens/client_related_screens/client_signup_screen.dart';
import '../../ui/screens/therapist_related_screens/therapist_registration_screen.dart';

String getGreeting() {
  var hour = DateTime.now().hour;
  if (hour < 12) {
    return 'Good morning';
  } else if (hour < 17) {
    return 'Good afternoon';
  } else {
    return 'Good evening';
  }
}

customLogoutButton(){
  return SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: logout,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF1E3A5F),
        padding: const EdgeInsets.symmetric(vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: const Text(
        'Log Out',
        style: TextStyle(fontSize: 16, color: Colors.white),
      ),
    ),
  );
}

/// Signs out of Firebase and Google, forgets the cached user and every
/// per-user controller (so the next account doesn't see stale sessions), and
/// returns to the login screen.
Future<void> performLogout() async {
  if (Get.isRegistered<NotificationService>()) {
    await Get.find<NotificationService>().stop();
  }
  await FirebaseAuth.instance.signOut();
  try {
    await GoogleSignIn.instance.signOut();
  } catch (_) {}
  if (Get.isRegistered<UserController>()) {
    Get.find<UserController>().setUserData(name: '', role: '', uid: '');
  }
  Get.offAll(() => const LoginScreen());
  // Drop everything except the app-wide services once the old screens are gone.
  Future.delayed(const Duration(milliseconds: 300), () {
    for (final remove in <Object? Function()>[
      () => Get.delete<ClientSessionsController>(force: true),
      () => Get.delete<TherapistSessionsController>(force: true),
      () => Get.delete<ClientHomeController>(force: true),
      () => Get.delete<ClientProfileController>(force: true),
      () => Get.delete<TherapistProfileController>(force: true),
      () => Get.delete<FeedbackController>(force: true),
      () => Get.delete<AvailabilityController>(force: true),
    ]) {
      try {
        remove();
      } catch (_) {}
    }
  });
}

logout() {
  Get.dialog(
    AlertDialog(
      title: const Text('Log Out'),
      content: const Text('Are you sure you want to log out?'),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            Get.back();
            await performLogout();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          child: const Text('Log Out'),
        ),
      ],
    ),
  );
}

showExitDialog() {
  Get.dialog(
    AlertDialog(
      title: const Text('Exit Confirmation'),
      content: const Text('Are you sure you want to exit this application?'),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () async {
            exit(0);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
          ),
          child: const Text('Exit'),
        ),
      ],
    ),
  );
}

Future<T?> navigate<T>(Widget screen) async {
  return Get.to<T>(screen);
}

navigateToLogin() {
  Get.to(() => const LoginScreen());
}

navigateToClientRegistration() {
  Get.to(() => const ClientSignupScreen());
}

navigateToTherapistRegistration() {
  Get.to(() => const TherapistSignupScreen());
}

Widget webImageWidget(String url, {double? height, double? width,Color? color,BoxFit? fit}) {
  if (kIsWeb) {
    return Image.network(
      url,
      fit: fit,
      color: color,
      height: height,
      width: width,
      errorBuilder: (context, error, stackTrace) {
        return webImageWidget(
            'assets/images/no_image_found.png',
            fit: BoxFit.fill);
      },
    );
  } else {
    return Image.asset(
      url,
      fit: fit,
      color: color,
      height: height,
      width: width,
    );
  }
}
