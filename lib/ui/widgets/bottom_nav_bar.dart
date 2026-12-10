
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:jp_wellness/core/utils/custom_widgets.dart';
import 'package:jp_wellness/data/controllers/client_profile_controller.dart';
import 'package:jp_wellness/data/controllers/therapist_profile_controller.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_home_screen.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_profile_screen.dart';
import 'package:jp_wellness/ui/screens/therapist_related_screens/therapist_dashboard_screen.dart';
import 'package:jp_wellness/ui/screens/therapist_related_screens/therapist_profie_screen.dart';

import '../../core/utils/colors.dart';
import '../../data/controllers/user_controller.dart';

class BottomNavBar extends StatelessWidget {
  final BuildContext context;
  final int selectedIndex;

  const BottomNavBar({
    super.key,
    required this.context,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    final userController = Get.find<UserController>();
    // final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

    return SafeArea(
      bottom: true,
      top: false,
      left: false,
      right: false,
      child: Transform.scale(
        scale: 1.1,
        child: BottomAppBar(
          color: Colors.transparent, // make transparent to show image
          shape: const CircularNotchedRectangle(),
          notchMargin: 1.0,
          elevation: 8,
          child: Container(
            margin: EdgeInsets.only(left: 10,right: 10),
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(CupertinoIcons.home, 'Home', () {
                  if (selectedIndex != 0) {
                    if(userController.userRole.value == 'therapist'){
                      navigate(TherapistDashboardScreen());
                      // TherapistProfileController().fetchProfile();
                    }
                    else{
                      navigate(ClientHomeScreenOne());
                    }
                  }
                }, selectedIndex == 0),

                _buildNavItem(CupertinoIcons.calendar_today, 'Bookings', () {
                  if (selectedIndex != 1) {
                    if(userController.userRole.value == 'therapist'){
                      navigate(const TherapistBookingsScreen());
                    }
                    else{
                      navigate(ClientHomeScreenTwo());
                    }
                  }
                }, selectedIndex == 1),

                // _buildNavItem(CupertinoIcons.creditcard, 'Payments', () {
                //   if (selectedIndex != 2) {
                //     if(userController.userRole.value == 'therapist'){
                //       // navigate(Therapist());
                //       // TherapistProfileController().fetchProfile();
                //     }
                //     else{
                //       Get.to(() => const ClientHomeScreenOne());
                //     }
                //   }
                // }, selectedIndex == 2),

                _buildNavItem(CupertinoIcons.person_solid, 'Profile', () {
                  if (selectedIndex != 2) {
                    // TherapistProfileController().fetchProfile();
                    if(userController.userRole.value == 'therapist'){
                      print('if chla hai therapist');
                      TherapistProfileController().fetchProfile();
                      navigate(TherapistProfileEditScreen());
                    }
                    else{
                      print('else chla hai client');
                      ClientProfileController().fetchProfile();
                      navigate(ClientProfileScreen());
                    }
                  }
                }, selectedIndex == 3),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, VoidCallback onTap, bool isActive) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon,
              size: 20,
              color: isActive ? MyColors.newPrimaryColor : MyColors.grey),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: isActive ? MyColors.newPrimaryColor : MyColors.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
