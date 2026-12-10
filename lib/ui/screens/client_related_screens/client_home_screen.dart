import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:jp_wellness/core/utils/custom_widgets.dart';
import 'package:jp_wellness/ui/widgets/bottom_nav_bar.dart';

import '../../../core/models/data_models.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/controllers/client_home_controller.dart';
import '../../../data/controllers/user_controller.dart';
import '../therapist_related_screens/therapist_list_screen.dart';

// Client Home Screen (First Screen)
class ClientHomeScreenOne extends StatefulWidget {
  static const String routeName = "/home_one";
  const ClientHomeScreenOne({super.key});

  @override
  State<ClientHomeScreenOne> createState() => _ClientHomeScreenOneState();
}

class _ClientHomeScreenOneState extends State<ClientHomeScreenOne> {
  final controller = Get.put(ClientHomeController());
  final userController = Get.find<UserController>();

  // @override
  // void initState() {
  //   super.initState();
  //   print('home one init');
  //   controller.loadFeaturedTherapists();
  // }

  @override
  Widget build(BuildContext context) {

    return PopScope(
      canPop: false,
      onPopInvoked: (val){
        showExitDialog();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Greeting
                  Row(
                    children: [
                      Expanded(
                        child: Obx(() => Text(
                          '${getGreeting()}, ${userController.userName.value}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        )),
                      ),
                      const NotificationBell(),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TextField(
                      textInputAction: TextInputAction.search,
                      onSubmitted: controller.search,
                      decoration: const InputDecoration(
                        icon: Icon(Icons.search, color: Colors.grey),
                        hintText: 'Search massage types, therapists...',
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Massage Type Chips
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: controller.massageTypes.length,
                      itemBuilder: (context, index) {
                        final type = controller.massageTypes[index];
                        return Obx(() {
                          final isSelected = controller.selectedMassageType.value == type.name;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: ChoiceChip(
                              label: Text(type.name),
                              selected: isSelected,
                              onSelected: (_) => controller.selectMassageType(type.name),
                              selectedColor: Colors.black,
                              backgroundColor: Colors.white,
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                  color: isSelected ? Colors.black : Colors.grey[300]!,
                                ),
                              ),
                            ),
                          );
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Featured Therapists
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Featured Therapists',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          // Empty massage type = list every approved therapist.
                          controller.selectMassageType('');
                          controller.searchQuery.value = '';
                          Get.to(() => TherapistListScreen());
                        },
                        child: const Text('See all'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  Obx(() {
                    if (controller.isLoadingFeatured.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (controller.featuredTherapists.isEmpty) {
                      return const Text('No featured therapists available');
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: controller.featuredTherapists.length,
                      itemBuilder: (context, index) {
                        final therapist = controller.featuredTherapists[index];
                        return _buildTherapistCard(therapist, controller);
                      },
                    );
                  }),
                  const SizedBox(height: 20),

                  // Start Booking Button
                  GestureDetector(
                    onTap: controller.quickBook,
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Start Booking',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 5),
                              Text(
                                'Choose type, time, and location in 60 seconds',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          Icon(Icons.arrow_forward_ios),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 0),
      ),
    );
  }

  Widget _buildTherapistCard(TherapistProfile therapist, ClientHomeController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey[300],
            child: const Icon(Icons.person, size: 30, color: Colors.white),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      therapist.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 5),
                    if (therapist.isApproved)
                      const Icon(Icons.verified, size: 16, color: Colors.blue),
                  ],
                ),
                const SizedBox(height: 5),
                Row(
                  children: List.generate(
                    5,
                        (index) => Icon(
                      index < therapist.rating ? Icons.star : Icons.star_border,
                      size: 14,
                      color: Colors.amber,
                    ),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  therapist.massageTypes.take(2).join(', '),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Available Now',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              // Column(
              //   children: controller.pricingMap.entries.map((entry) {
              //     return Container(
              //       margin: const EdgeInsets.only(bottom: 8),
              //       padding: const EdgeInsets.all(12),
              //       decoration: BoxDecoration(
              //         color: Colors.grey[50],
              //         border: Border.all(color: Colors.grey[300]!),
              //         borderRadius: BorderRadius.circular(8),
              //       ),
              //       child: Row(
              //         children: [
              //           Expanded(
              //             child: Column(
              //               crossAxisAlignment: CrossAxisAlignment.start,
              //               children: [
              //                 Text(
              //                   '${entry.key} minutes',
              //                   style: const TextStyle(
              //                     fontSize: 15,
              //                     fontWeight: FontWeight.w500,
              //                     color: Colors.black,
              //                   ),
              //                 ),
              //                 const SizedBox(height: 4),
              //                 Text(
              //                   '\$${entry.value}',
              //                   style: TextStyle(
              //                     fontSize: 14,
              //                     color: Colors.grey[700],
              //                   ),
              //                 ),
              //               ],
              //             ),
              //           ),
              //         ],
              //       ),
              //     );
              //   }).toList(),
              // ),
              // Text(
              //   '${therapist.yearsOfExperience * 60} min',
              //   style: const TextStyle(
              //     fontSize: 12,
              //     fontWeight: FontWeight.w500,
              //   ),
              // ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  controller.selectMassageType(
                      therapist.massageTypes.isNotEmpty ? therapist.massageTypes.first : '');
                  controller.searchQuery.value = '';
                  controller.selectDate(DateTime.now());
                  Get.to(() => TherapistListScreen());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Book Now',
                  style: TextStyle(fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Client Home Screen (Second Screen - Booking Details)
class ClientHomeScreenTwo extends StatefulWidget {
  static const String routeName = "/home-two";
  const ClientHomeScreenTwo({super.key});

  @override
  State<ClientHomeScreenTwo> createState() => _ClientHomeScreenTwoState();
}

class _ClientHomeScreenTwoState extends State<ClientHomeScreenTwo> {

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ClientHomeController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Logo
              Image.asset(
                'assets/icons/app_icon.png', // Add your logo
                height: 80,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 80,
                    child: const Column(
                      children: [
                        Icon(Icons.spa, size: 40, color: Color(0xFFD4AF37)),
                        Text(
                          'JP Wellness',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFD4AF37),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              const Text(
                'Welcome back',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Book a mobile massage',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 40),

              // Select Massage
              Obx(() => _buildSelectionTile(
                icon: Icons.spa,
                title: 'Select massage',
                value: controller.selectedMassageType.value.isEmpty
                    ? null
                    : controller.selectedMassageType.value,
                onTap: () => _showMassageTypeSheet(context, controller),
              )),

              // _buildSelectionTile(
              //   icon: Icons.spa,
              //   title: 'Select massage',
              //   value: controller.selectedMassageType.value.isEmpty
              //       ? null
              //       : controller.selectedMassageType.value,
              //   onTap: () => _showMassageTypeSheet(context, controller),
              // ),
              const SizedBox(height: 15),

              // Choose Date
              Obx(() => _buildSelectionTile(
                icon: Icons.calendar_today,
                title: 'Choose date',
                value: controller.selectedDate.value == null
                    ? null
                    : DateFormat('MMMM dd').format(controller.selectedDate.value!),
                onTap: () => _selectDate(context, controller),
              )),

              // _buildSelectionTile(
              //   icon: Icons.calendar_today,
              //   title: 'Choose date',
              //   value: controller.selectedDate.value == null
              //       ? 'April 10'
              //       : DateFormat('MMMM dd').format(controller.selectedDate.value!),
              //   onTap: () => _selectDate(context, controller),
              // ),
              const SizedBox(height: 15),

              // Set Duration
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Set duration',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Obx(() => Row(
                children: controller.durations.map((duration) {
                  final isSelected = controller.selectedDuration.value == duration;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Center(child: Text('$duration min')),
                        selected: isSelected,
                        onSelected: (_) => controller.selectDuration(duration),
                        selectedColor: Colors.black,
                        backgroundColor: Colors.white,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: isSelected ? Colors.black : Colors.grey[300]!,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              )),
              const Spacer(),

              // Find Therapist Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: controller.findTherapist,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A5F),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Find Therapist',
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 1),
    );
  }

  Widget _buildSelectionTile({
    required IconData icon,
    required String title,
    String? value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8E1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: const Color(0xFFD4AF37)),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                value ?? title,
                style: TextStyle(
                  fontSize: 16,
                  color: value != null ? Colors.black : Colors.grey,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  void _showMassageTypeSheet(BuildContext context, ClientHomeController controller) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(10),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Massage Type',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ...controller.massageTypes.map((type) {
              return ListTile(
                leading: Icon(type.icon),
                title: Text(type.name),
                onTap: () {
                  controller.selectMassageType(type.name);
                  Get.back();
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, ClientHomeController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      controller.selectDate(picked);
    }
  }

}
