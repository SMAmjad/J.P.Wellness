import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../core/services/auth_service.dart';
import '../../ui/screens/role_selection/role_selection_screen.dart';

class SplashController extends GetxController {
  @override
  void onInit() {
    super.onInit();
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    await Future.delayed(const Duration(seconds: 3));

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Get.offAll(() => const RoleSelectionScreen());
      return;
    }

    try {
      await AuthService.routeSignedInUser(user);
    } catch (_) {
      // Offline or profile unreadable: let the user pick a path again.
      Get.offAll(() => const RoleSelectionScreen());
    }
  }
}
