
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jp_wellness/core/utils/colors.dart';

import '../../../core/utils/custom_widgets.dart';
import '../../../data/controllers/role_selection_controller.dart';

// ============================================
// ROLE SELECTION SCREEN
// ============================================
class RoleSelectionScreen extends StatelessWidget {
  static const String routeName = "/role-selection";
  const RoleSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final RoleSelectionController controller = Get.put(RoleSelectionController());

    return PopScope(
      canPop: false,
      onPopInvoked: (val){
        showExitDialog();
      },
      child: Scaffold(
        extendBody: true,
        backgroundColor: MyColors.mainSecondaryColor,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 50),

                    // Welcome to text
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'Welcome to',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Image.asset(
                      'assets/icons/app_icon.png',
                      height: 140,
                      width: 140,
                      semanticLabel: 'JP Wellness',
                    ),
                    const SizedBox(height: 24),

                    // Let's get you started text
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        "Let's get you started. Who are you?",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // I'm a Client Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: InkWell(
                        onTap: () => controller.selectRole('client'),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F4F8),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFB8E0ED),
                              width: 1,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 24,
                            horizontal: 20,
                          ),
                          child: Column(
                            children: [
                              // Icon
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.person_outline,
                                    color: Color(0xFF4ABEDC),
                                    size: 32,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Title
                              const Text(
                                "I'm a Client",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Subtitle
                              Text(
                                'Book a massage in minutes',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // I'm a Therapist Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: InkWell(
                        onTap: () => controller.selectRole('therapist'),
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F4F8),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFB8E0ED),
                              width: 1,
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 24,
                            horizontal: 20,
                          ),
                          child: Column(
                            children: [
                              // Icon
                              Container(
                                width: 56,
                                height: 56,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.spa_outlined,
                                    color: Color(0xFF4ABEDC),
                                    size: 32,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Title
                              const Text(
                                "I'm a Therapist",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Subtitle
                              Text(
                                'Get booked & earn securely',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 80),

                    // Already have an account? Log in
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Column(
                        children: [
                          Text(
                            'Already have an account?',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          GestureDetector(
                            onTap: () => navigateToLogin(),
                            child: const Text(
                              'Log in',
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
