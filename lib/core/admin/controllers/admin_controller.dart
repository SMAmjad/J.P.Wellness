
import 'package:get/get.dart';
import 'package:jp_wellness/core/admin/view/client_view.dart';
import 'package:jp_wellness/core/admin/view/session_view.dart';
import 'package:jp_wellness/core/admin/view/therapist_view.dart';
import 'package:jp_wellness/core/services/firebase_service.dart';
import 'package:jp_wellness/core/utils/custom_widgets.dart';
import 'package:jp_wellness/ui/screens/login_screen.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class DashboardController extends GetxController {
  final FirebaseAdminService _firebaseService = Get.find<FirebaseAdminService>();

  final currentIndex = 0.obs;
  final isLoading = false.obs;

  final statistics = <String, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadStatistics();
  }

  Future<void> loadStatistics() async {
    try {
      isLoading.value = true;
      final stats = await _firebaseService.getStatistics();
      statistics.value = stats;
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to load statistics',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    currentIndex.value = index;
  }

  Future<void> logout() async {
    try {
      await _firebaseService.signOut();
      navigate(LoginScreen());
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to logout',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  void navigateToClients() {
    navigate(ClientsView());
  }

  void navigateToTherapists() {
    navigate(TherapistsView());
  }

  void navigateToSessions() {
    navigate(SessionsView());
  }

  String get adminEmail => _firebaseService.currentUser?.email ?? '';
}