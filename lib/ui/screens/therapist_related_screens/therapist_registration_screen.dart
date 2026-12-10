
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:jp_wellness/core/utils/colors.dart';
//
// import '../../../data/controllers/therapist_registration_controller.dart';
//
// // Therapist Signup Screen
// class TherapistSignupScreen extends StatelessWidget {
//   static const String routeName = "/therapist-signup";
//   const TherapistSignupScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final TherapistSignupController controller = Get.put(TherapistSignupController());
//
//     return Scaffold(
//       backgroundColor: MyColors.mainSecondaryColor,
//       extendBody: true,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             child: Container(
//               constraints: const BoxConstraints(maxWidth: 400),
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(30),
//               ),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const SizedBox(height: 40),
//
//                   // Title
//                   const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 32),
//                     child: Text(
//                       'Therapist\nRegistration',
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.black,
//                         height: 1.2,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 30),
//
//                   // Upload License & Insurance
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: Column(
//                       children: [
//                         GestureDetector(
//                           onTap: () {
//                             Get.bottomSheet(
//                               Container(
//                                 padding: const EdgeInsets.all(20),
//                                 decoration: const BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.vertical(
//                                     top: Radius.circular(20),
//                                   ),
//                                 ),
//                                 child: Column(
//                                   mainAxisSize: MainAxisSize.min,
//                                   children: [
//                                     const Text(
//                                       'Upload Documents',
//                                       style: TextStyle(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.w600,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 20),
//                                     ListTile(
//                                       leading: const Icon(Icons.description),
//                                       title: const Text('Upload License'),
//                                       onTap: () {
//                                         Get.back();
//                                         controller.pickLicenseFile();
//                                       },
//                                     ),
//                                     ListTile(
//                                       leading: const Icon(Icons.security),
//                                       title: const Text('Upload Insurance'),
//                                       onTap: () {
//                                         Get.back();
//                                         controller.pickInsuranceFile();
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           },
//                           child: Container(
//                             padding: const EdgeInsets.all(20),
//                             decoration: BoxDecoration(
//                               border: Border.all(color: Colors.grey[300]!),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Column(
//                               children: [
//                                 Icon(
//                                   Icons.cloud_upload_outlined,
//                                   size: 40,
//                                   color: Colors.grey[600],
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Text(
//                                   'Upload License & Insurance',
//                                   style: TextStyle(
//                                     fontSize: 14,
//                                     color: Colors.grey[700],
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Obx(() => Column(
//                                   children: [
//                                     if (controller.licenseFile.value != null)
//                                       Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           const Icon(Icons.check_circle,
//                                               color: Colors.green, size: 16),
//                                           const SizedBox(width: 4),
//                                           Text(
//                                             'License uploaded',
//                                             style: TextStyle(
//                                               fontSize: 12,
//                                               color: Colors.green[700],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     if (controller.insuranceFile.value != null)
//                                       Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           const Icon(Icons.check_circle,
//                                               color: Colors.green, size: 16),
//                                           const SizedBox(width: 4),
//                                           Text(
//                                             'Insurance uploaded',
//                                             style: TextStyle(
//                                               fontSize: 12,
//                                               color: Colors.green[700],
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                   ],
//                                 )),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Full Name
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: TextField(
//                       controller: controller.fullNameController,
//                       decoration: InputDecoration(
//                         hintText: 'Full Name',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Email
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: TextField(
//                       controller: controller.emailController,
//                       keyboardType: TextInputType.emailAddress,
//                       decoration: InputDecoration(
//                         hintText: 'Email',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Phone
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: TextField(
//                       controller: controller.phoneController,
//                       keyboardType: TextInputType.phone,
//                       decoration: InputDecoration(
//                         hintText: 'Phone Number',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Address with location icon
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: TextField(
//                       controller: controller.addressController,
//                       decoration: InputDecoration(
//                         hintText: 'Address',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.my_location, color: Colors.blue[700]),
//                           onPressed: () => controller.getCurrentLocation(),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Service Radius
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: TextField(
//                       controller: controller.serviceRadiusController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         hintText: 'Service Radius (km)',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Years of Experience
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: TextField(
//                       controller: controller.yearsOfExperienceController,
//                       keyboardType: TextInputType.number,
//                       decoration: InputDecoration(
//                         hintText: 'Years of Experience',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Select Massage Types Dropdown
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: GestureDetector(
//                       onTap: () {
//                         Get.bottomSheet(
//                           Container(
//                             padding: const EdgeInsets.all(20),
//                             height: 500,
//                             decoration: const BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.vertical(
//                                 top: Radius.circular(20),
//                               ),
//                             ),
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 const Text(
//                                   'Select Massage Types',
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 20),
//                                 Expanded(
//                                   child: ListView.builder(
//                                     itemCount: controller.massageTypes.length,
//                                     itemBuilder: (context, index) {
//                                       String type = controller.massageTypes[index];
//
//                                       return Obx(() {
//                                         bool isSelected = controller.selectedMassageTypes.contains(type);
//
//                                         return CheckboxListTile(
//                                           title: Text(type),
//                                           value: isSelected,
//                                           onChanged: (bool? value) {
//                                             controller.toggleMassageType(type);
//                                           },
//                                           activeColor: const Color(0xFF0A1E3D),
//                                         );
//                                       });
//                                     },
//                                   ),
//                                 ),
//                                 SizedBox(
//                                   width: double.infinity,
//                                   child: ElevatedButton(
//                                     onPressed: () => Get.back(),
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: const Color(0xFF0A1E3D),
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(8),
//                                       ),
//                                       padding: const EdgeInsets.symmetric(vertical: 16),
//                                     ),
//                                     child: const Text(
//                                       'Done',
//                                       style: TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.w500,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       },
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.grey[50],
//                           border: Border.all(color: Colors.grey[300]!),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Expanded(
//                               child: Obx(() => Text(
//                                 controller.selectedMassageTypes.isEmpty
//                                     ? 'Select Massage Types Offered'
//                                     : controller.selectedMassageTypes.length == 1
//                                     ? controller.selectedMassageTypes.first
//                                     : '${controller.selectedMassageTypes.length} types selected',
//                                 style: TextStyle(
//                                   color: controller.selectedMassageTypes.isEmpty
//                                       ? Colors.grey[400]
//                                       : Colors.black,
//                                   fontSize: 15,
//                                 ),
//                               )),
//                             ),
//                             Icon(
//                               Icons.arrow_drop_down,
//                               color: Colors.grey[600],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Password input
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: Obx(() => TextField(
//                       controller: controller.passwordController,
//                       obscureText: controller.obscurePassword.value,
//                       decoration: InputDecoration(
//                         hintText: 'Password',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             controller.obscurePassword.value
//                                 ? Icons.visibility_off
//                                 : Icons.visibility,
//                             color: Colors.grey[600],
//                           ),
//                           onPressed: controller.togglePasswordVisibility,
//                         ),
//                       ),
//                     )),
//                   ),
//                   const SizedBox(height: 16),
//
//                   // Confirm Password input
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: Obx(() => TextField(
//                       controller: controller.confirmPasswordController,
//                       obscureText: controller.obscureConfirmPassword.value,
//                       decoration: InputDecoration(
//                         hintText: 'Confirm Password',
//                         hintStyle: TextStyle(
//                           color: Colors.grey[400],
//                           fontSize: 15,
//                         ),
//                         filled: true,
//                         fillColor: Colors.grey[50],
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[300]!),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(8),
//                           borderSide: BorderSide(color: Colors.grey[400]!),
//                         ),
//                         contentPadding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 16,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             controller.obscureConfirmPassword.value
//                                 ? Icons.visibility_off
//                                 : Icons.visibility,
//                             color: Colors.grey[600],
//                           ),
//                           onPressed: controller.toggleConfirmPasswordVisibility,
//                         ),
//                       ),
//                     )),
//                   ),
//                   const SizedBox(height: 24),
//
//                   // Sign Up button
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: Obx(() => SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: ElevatedButton(
//                         onPressed: controller.isLoading.value
//                             ? null
//                             : () => controller.signUpTherapist(),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFF0A1E3D),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           elevation: 0,
//                         ),
//                         child: controller.isLoading.value
//                             ? const SizedBox(
//                           height: 20,
//                           width: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             valueColor: AlwaysStoppedAnimation<Color>(
//                                 Colors.white),
//                           ),
//                         )
//                             : const Text(
//                           'Sign Up',
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontSize: 16,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                     )),
//                   ),
//                   const SizedBox(height: 30),
//
//                   // Already have an account
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 32),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Text(
//                           'Already have an account? ',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey[600],
//                           ),
//                         ),
//                         GestureDetector(
//                           onTap: () => Get.back(),
//                           child: const Text(
//                             'Log in',
//                             style: TextStyle(
//                               fontSize: 14,
//                               color: Colors.black,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 40),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jp_wellness/core/utils/colors.dart';

import '../../../data/controllers/therapist_registration_controller.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

// Therapist Signup Screen
class TherapistSignupScreen extends StatelessWidget {
  static const String routeName = "/therapist-signup";
  const TherapistSignupScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TherapistSignupController controller = Get.put(TherapistSignupController());

    return Scaffold(
      backgroundColor: MyColors.mainSecondaryColor,
      extendBody: true,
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
                  const SizedBox(height: 40),

                  // Title
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Therapist\nRegistration',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Upload License & Insurance
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () {
                            Get.bottomSheet(
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(20),
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Upload Documents',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 20),
                                    ListTile(
                                      leading: const Icon(Icons.description),
                                      title: const Text('Upload License'),
                                      onTap: () {
                                        Get.back();
                                        controller.pickLicenseFile();
                                      },
                                    ),
                                    ListTile(
                                      leading: const Icon(Icons.security),
                                      title: const Text('Upload Insurance'),
                                      onTap: () {
                                        Get.back();
                                        controller.pickInsuranceFile();
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.cloud_upload_outlined,
                                  size: 40,
                                  color: Colors.grey[600],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Upload License & Insurance',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Obx(() => Column(
                                  children: [
                                    if (controller.licenseFile.value != null)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.check_circle,
                                              color: Colors.green, size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            'License uploaded',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.green[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                    if (controller.insuranceFile.value != null)
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.check_circle,
                                              color: Colors.green, size: 16),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Insurance uploaded',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.green[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                )),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Full Name
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: TextField(
                      controller: controller.fullNameController,
                      decoration: InputDecoration(
                        hintText: 'Full Name',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Email
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: TextField(
                      controller: controller.emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Email',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Phone
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: TextField(
                      controller: controller.phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: 'Phone Number',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Address with location icon
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: TextField(
                      controller: controller.addressController,
                      decoration: InputDecoration(
                        hintText: 'Address',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.my_location, color: Colors.blue[700]),
                          onPressed: () => controller.getCurrentLocation(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Service Radius
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: TextField(
                      controller: controller.serviceRadiusController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Service Radius (km)',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Years of Experience
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: TextField(
                      controller: controller.yearsOfExperienceController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Years of Experience',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Select Massage Types Dropdown
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: GestureDetector(
                      onTap: () {
                        Get.bottomSheet(
                          Container(
                            padding: const EdgeInsets.all(20),
                            height: 500,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Select Massage Types',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Expanded(
                                  child: ListView.builder(
                                    itemCount: controller.massageTypes.length,
                                    itemBuilder: (context, index) {
                                      String type = controller.massageTypes[index];

                                      return Obx(() {
                                        bool isSelected = controller.selectedMassageTypes.contains(type);

                                        return CheckboxListTile(
                                          title: Text(type),
                                          value: isSelected,
                                          onChanged: (bool? value) {
                                            controller.toggleMassageType(type);
                                          },
                                          activeColor: const Color(0xFF0A1E3D),
                                        );
                                      });
                                    },
                                  ),
                                ),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () => Get.back(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF0A1E3D),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      padding: const EdgeInsets.symmetric(vertical: 16),
                                    ),
                                    child: const Text(
                                      'Done',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Obx(() => Text(
                                controller.selectedMassageTypes.isEmpty
                                    ? 'Select Massage Types Offered'
                                    : controller.selectedMassageTypes.length == 1
                                    ? controller.selectedMassageTypes.first
                                    : '${controller.selectedMassageTypes.length} types selected',
                                style: TextStyle(
                                  color: controller.selectedMassageTypes.isEmpty
                                      ? Colors.grey[400]
                                      : Colors.black,
                                  fontSize: 15,
                                ),
                              )),
                            ),
                            Icon(
                              Icons.arrow_drop_down,
                              color: Colors.grey[600],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Pricing & Duration Section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Pricing & Duration',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                _showAddPricingDialog(context, controller);
                              },
                              icon: const Icon(
                                Icons.add_circle,
                                color: Color(0xFF0A1E3D),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Obx(() {
                          if (controller.pricingMap.isEmpty) {
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey[50],
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  'No pricing added yet. Tap + to add.',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            );
                          }

                          return Column(
                            children: controller.pricingMap.entries.map((entry) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  border: Border.all(color: Colors.grey[300]!),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${entry.key} minutes',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '\$${entry.value}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[700],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        IconButton(
                                          icon: const Icon(
                                            Icons.edit,
                                            size: 20,
                                            color: Colors.blue,
                                          ),
                                          onPressed: () {
                                            _showEditPricingDialog(
                                                context, controller, entry.key, entry.value);
                                          },
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete,
                                            size: 20,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            controller.removePricing(entry.key);
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Password input
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Obx(() => TextField(
                      controller: controller.passwordController,
                      obscureText: controller.obscurePassword.value,
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.obscurePassword.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey[600],
                          ),
                          onPressed: controller.togglePasswordVisibility,
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(height: 16),

                  // Confirm Password input
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Obx(() => TextField(
                      controller: controller.confirmPasswordController,
                      obscureText: controller.obscureConfirmPassword.value,
                      decoration: InputDecoration(
                        hintText: 'Confirm Password',
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Colors.grey[400]!),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            controller.obscureConfirmPassword.value
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey[600],
                          ),
                          onPressed: controller.toggleConfirmPasswordVisibility,
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(height: 24),

                  // Sign Up button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Obx(() => SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: controller.isLoading.value
                            ? null
                            : () => controller.signUpTherapist(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0A1E3D),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: controller.isLoading.value
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white),
                          ),
                        )
                            : const Text(
                          'Sign Up',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(height: 30),

                  // Already have an account
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Get.back(),
                          child: const Text(
                            'Log in',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Add Pricing Dialog
  void _showAddPricingDialog(BuildContext context, TherapistSignupController controller) {
    final durationController = TextEditingController();
    final priceController = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text('Add Pricing'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Duration (minutes)',
                hintText: 'e.g., 60, 90, 120',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Price (\$)',
                hintText: 'e.g., 100',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (durationController.text.isEmpty || priceController.text.isEmpty) {
                showAppSnack(
                  'Error',
                  'Please fill in all fields',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              final duration = durationController.text.trim();
              final price = int.tryParse(priceController.text.trim());

              if (price == null || price <= 0) {
                showAppSnack(
                  'Error',
                  'Please enter a valid price',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              if (controller.pricingMap.containsKey(duration)) {
                showAppSnack(
                  'Error',
                  'This duration already exists',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              if (controller.pricingMap.length >= 4) {
                showAppSnack(
                  'Error',
                  'Maximum 4 pricing options allowed',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              controller.addPricing(duration, price);
              Get.back();
              showAppSnack(
                'Success',
                'Pricing added successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A1E3D),
            ),
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // Edit Pricing Dialog
  void _showEditPricingDialog(
      BuildContext context,
      TherapistSignupController controller,
      String currentDuration,
      int currentPrice
      ) {
    final durationController = TextEditingController(text: currentDuration);
    final priceController = TextEditingController(text: currentPrice.toString());

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text('Edit Pricing'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Duration (minutes)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Price (\$)',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (durationController.text.isEmpty || priceController.text.isEmpty) {
                showAppSnack(
                  'Error',
                  'Please fill in all fields',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              final duration = durationController.text.trim();
              final price = int.tryParse(priceController.text.trim());

              if (price == null || price <= 0) {
                showAppSnack(
                  'Error',
                  'Please enter a valid price',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              if (duration != currentDuration && controller.pricingMap.containsKey(duration)) {
                showAppSnack(
                  'Error',
                  'This duration already exists',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                return;
              }

              controller.updatePricing(currentDuration, duration, price);
              Get.back();
              showAppSnack(
                'Success',
                'Pricing updated successfully',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.green,
                colorText: Colors.white,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0A1E3D),
            ),
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}