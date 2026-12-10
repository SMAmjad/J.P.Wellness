
// ============================================
// ROLE SELECTION CONTROLLER
// ============================================
import 'package:get/get.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:jp_wellness/core/utils/custom_widgets.dart';
import 'package:jp_wellness/ui/screens/therapist_related_screens/therapist_registration_screen.dart';

import '../../ui/screens/client_related_screens/client_signup_screen.dart';

class RoleSelectionController extends GetxController {
  final selectedRole = Rx<String?>(null);

  void selectRole(String role) {
    selectedRole.value = role;

    if (role == 'client') {
      // Navigate to client signup
      // navigateToClientRegistration();
      navigate(ClientSignupScreen());
    } else if (role == 'therapist') {
      // navigateToTherapistRegistration();
      navigate(TherapistSignupScreen());
    }
  }
}
