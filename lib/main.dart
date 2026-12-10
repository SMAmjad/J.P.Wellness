import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:workmanager/workmanager.dart';
import 'package:get/get.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/book_session_screen.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_home_screen.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_profile_screen.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_signup_screen.dart';
import 'package:jp_wellness/ui/screens/login_screen.dart';
import 'package:jp_wellness/ui/screens/role_selection/role_selection_screen.dart';
import 'package:jp_wellness/ui/screens/splash/splash_screen.dart';
import 'package:jp_wellness/ui/screens/therapist_related_screens/therapist_list_screen.dart';
import 'package:jp_wellness/ui/screens/therapist_related_screens/therapist_profie_screen.dart';

import 'core/services/auth_service.dart';
import 'core/utils/app_snack.dart';
import 'core/services/firebase_service.dart';
import 'core/services/notification_service.dart';
import 'data/controllers/user_controller.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Send crashes to Firebase Crashlytics in release builds. In debug builds
  // the default handlers stay, so errors are printed to the console.
  await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(kReleaseMode);
  if (kReleaseMode) {
    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  // Let Flutter draw behind system bars
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

  // Older Android versions lack the Let's Encrypt chain; trust it explicitly.
  try {
    final data = await PlatformAssetBundle().load('assets/ca/lets-encrypt-r3.pem');
    SecurityContext.defaultContext.setTrustedCertificatesBytes(data.buffer.asUint8List());
  } catch (_) {}

  try {
    await AuthService.initGoogle();
  } catch (e) {
    debugPrint('Google sign-in unavailable: $e');
  }

  Get.put(UserController(), permanent: true);
  Get.put(FirebaseAdminService(), permanent: true);
  Get.put(NotificationService(), permanent: true);
  try {
    await NotificationService.initPlugin();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await Workmanager().initialize(notificationCallbackDispatcher);
    }
  } catch (e) {
    debugPrint('Notifications unavailable: $e');
  }
  runApp(const JpWellnessApp());
}

class JpWellnessApp extends StatelessWidget {
  const JpWellnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'JP Wellness',
      scaffoldMessengerKey: appMessengerKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: SplashScreen.routeName,
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(name: '/role-selection', page: () => const RoleSelectionScreen()),
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/client-signup', page: () => const ClientSignupScreen()),
        GetPage(name: '/home-one', page: () => const ClientHomeScreenOne()),
        GetPage(name: '/home-two', page: () => const ClientHomeScreenTwo()),
        GetPage(name: '/therapist-profile-edit', page: () => const TherapistProfileEditScreen()),
        GetPage(name: '/therapist-list', page: () => const TherapistListScreen()),
        GetPage(name: '/client-profile', page: () => const ClientProfileScreen()),
        GetPage(name: '/therapist-profile', page: () => const TherapistProfileScreen()),
      ],
    );
  }
}
