// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../../../data/controllers/therapist_profile_controller.dart';
// import '../../widgets/bottom_nav_bar.dart';
//
// // View
// class TherapistProfileEditScreen extends StatelessWidget {
//   static const String routeName = "/therapist-profile-edit";
//   const TherapistProfileEditScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.put(TherapistProfileController());
//
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () => Get.back(),
//         ),
//         title: const Text(
//           'Edit Profile',
//           style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
//         ),
//         centerTitle: true,
//       ),
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         if (controller.profile.value == null) {
//           return const Center(child: Text('Profile not found'));
//         }
//
//         return SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.all(20.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Profile Picture
//                 Center(
//                   child: Stack(
//                     children: [
//                       CircleAvatar(
//                         radius: 50,
//                         backgroundColor: Colors.grey[300],
//                         child: const Icon(Icons.person, size: 50, color: Colors.white),
//                       ),
//                       Positioned(
//                         bottom: 0,
//                         right: 0,
//                         child: Container(
//                           padding: const EdgeInsets.all(4),
//                           decoration: const BoxDecoration(
//                             color: Colors.black,
//                             shape: BoxShape.circle,
//                           ),
//                           child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//
//                 // Full Name
//                 _buildLabel('Full Name'),
//                 _buildTextField(controller.nameController),
//                 const SizedBox(height: 20),
//
//                 // Bio/About Me
//                 _buildLabel('Bio/About Me'),
//                 _buildTextField(
//                   controller.bioController,
//                   maxLines: 4,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // Years of Experience
//                 _buildLabel('Years of Experience'),
//                 _buildTextField(
//                   controller.yearsController,
//                   keyboardType: TextInputType.number,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // Phone
//                 _buildLabel('Phone Number'),
//                 _buildTextField(
//                   controller.phoneController,
//                   keyboardType: TextInputType.phone,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // Address
//                 _buildLabel('Address'),
//                 _buildTextField(
//                   controller.addressController,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // Massage Radius
//                 _buildLabel('Massage Radius (km)'),
//                 _buildTextField(
//                   controller.radiusController,
//                   keyboardType: TextInputType.number,
//                 ),
//                 const SizedBox(height: 20),
//
//                 // Massage Types
//                 _buildLabel('Massage Types Offered'),
//                 const SizedBox(height: 10),
//                 Obx(() => Wrap(
//                   spacing: 10,
//                   runSpacing: 10,
//                   children: controller.availableMassageTypes.map((type) {
//                     final isSelected = controller.selectedMassageTypes.contains(type);
//                     return GestureDetector(
//                       onTap: () => controller.toggleMassageType(type),
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                         decoration: BoxDecoration(
//                           color: isSelected ? Colors.black : Colors.white,
//                           border: Border.all(
//                             color: isSelected ? Colors.black : Colors.grey[300]!,
//                           ),
//                           borderRadius: BorderRadius.circular(25),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             if (isSelected)
//                               const Icon(Icons.check, size: 16, color: Colors.white),
//                             if (isSelected) const SizedBox(width: 5),
//                             Text(
//                               type,
//                               style: TextStyle(
//                                 color: isSelected ? Colors.white : Colors.black,
//                                 fontSize: 14,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 )),
//                 const SizedBox(height: 30),
//
//                 // Account Number (Read-only)
//                 _buildLabel('Account Number'),
//                 Container(
//                   padding: const EdgeInsets.all(15),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[100],
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Row(
//                     children: [
//                       Text(
//                         '•••• ${controller.profile.value!.uid.substring(controller.profile.value!.uid.length - 4)}',
//                         style: const TextStyle(fontSize: 16),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//
//                 // Save Button
//                 Obx(() => SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                     onPressed: controller.isSaving.value ? null : controller.updateProfile,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF1E3A5F),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(8),
//                       ),
//                     ),
//                     child: controller.isSaving.value
//                         ? const SizedBox(
//                       height: 20,
//                       width: 20,
//                       child: CircularProgressIndicator(
//                         color: Colors.white,
//                         strokeWidth: 2,
//                       ),
//                     )
//                         : const Text(
//                       'Save Changes',
//                       style: TextStyle(fontSize: 16, color: Colors.white),
//                     ),
//                   ),
//                 )),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         );
//       }),
//       bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 3),
//     );
//   }
//
//   Widget _buildLabel(String text) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 8),
//       child: Text(
//         text,
//         style: const TextStyle(
//           fontSize: 14,
//           fontWeight: FontWeight.w500,
//           color: Colors.black87,
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(
//       TextEditingController controller, {
//         int maxLines = 1,
//         TextInputType? keyboardType,
//       }) {
//     return TextField(
//       controller: controller,
//       maxLines: maxLines,
//       keyboardType: keyboardType,
//       decoration: InputDecoration(
//         filled: true,
//         fillColor: Colors.grey[100],
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide.none,
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(8),
//           borderSide: const BorderSide(color: Color(0xFF1E3A5F), width: 1.5),
//         ),
//         contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
//       ),
//     );
//   }
// }

// View
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/controllers/therapist_profile_controller.dart';
import '../../../core/utils/custom_widgets.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class TherapistProfileEditScreen extends StatelessWidget {
  static const String routeName = "/therapist-profile-edit";
  const TherapistProfileEditScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TherapistProfileController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Edit Profile',
          style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.profile.value == null) {
          return const Center(child: Text('Profile not found'));
        }

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Picture
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.grey[300],
                        child: const Icon(Icons.person, size: 50, color: Colors.white),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Full Name
                _buildLabel('Full Name'),
                _buildTextField(controller.nameController),
                const SizedBox(height: 20),

                // Bio/About Me
                _buildLabel('Bio/About Me'),
                _buildTextField(
                  controller.bioController,
                  maxLines: 4,
                ),
                const SizedBox(height: 20),

                // Years of Experience
                _buildLabel('Years of Experience'),
                _buildTextField(
                  controller.yearsController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),

                // Phone
                _buildLabel('Phone Number'),
                _buildTextField(
                  controller.phoneController,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),

                // Address
                _buildLabel('Address'),
                _buildTextField(
                  controller.addressController,
                ),
                const SizedBox(height: 20),

                // Massage Radius
                _buildLabel('Massage Radius (km)'),
                _buildTextField(
                  controller.radiusController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),

                // Massage Types
                _buildLabel('Massage Types Offered'),
                const SizedBox(height: 10),
                Obx(() => Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: controller.availableMassageTypes.map((type) {
                    final isSelected = controller.selectedMassageTypes.contains(type);
                    return GestureDetector(
                      onTap: () => controller.toggleMassageType(type),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.black : Colors.white,
                          border: Border.all(
                            color: isSelected ? Colors.black : Colors.grey[300]!,
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isSelected)
                              const Icon(Icons.check, size: 16, color: Colors.white),
                            if (isSelected) const SizedBox(width: 5),
                            Text(
                              type,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                )),
                const SizedBox(height: 30),

                // Pricing & Duration Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLabel('Pricing & Duration'),
                    IconButton(
                      onPressed: () {
                        _showAddPricingDialog(context, controller);
                      },
                      icon: const Icon(
                        Icons.add_circle,
                        color: Color(0xFF1E3A5F),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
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
                const SizedBox(height: 30),

                // Account Number (Read-only)
                _buildLabel('Account Number'),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '•••• ${controller.profile.value!.uid.substring(controller.profile.value!.uid.length - 4)}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Save Button
                Obx(() => SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: controller.isSaving.value ? null : controller.updateProfile,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A5F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: controller.isSaving.value
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : const Text(
                      'Save Changes',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                )),
                const SizedBox(height: 30),

                // Log Out Button
                customLogoutButton(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 2),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller, {
        int maxLines = 1,
        TextInputType? keyboardType,
      }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.grey[100],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1E3A5F), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      ),
    );
  }

  // Add Pricing Dialog
  void _showAddPricingDialog(BuildContext context, TherapistProfileController controller) {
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
              backgroundColor: const Color(0xFF1E3A5F),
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
      TherapistProfileController controller,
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
              backgroundColor: const Color(0xFF1E3A5F),
            ),
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
