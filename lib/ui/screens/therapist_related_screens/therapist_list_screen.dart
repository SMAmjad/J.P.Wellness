
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:intl/intl.dart';

import '../../../core/models/data_models.dart';
import '../../../core/utils/custom_widgets.dart';
import '../../../data/controllers/client_home_controller.dart';
import '../../../data/controllers/therapist_list_controller.dart';
import '../client_related_screens/book_session_screen.dart';

// Therapist List Screen
class TherapistListScreen extends StatelessWidget {
  static const String routeName = "/therapist-list";
  const TherapistListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TherapistListController());
    final homeController = Get.find<ClientHomeController>();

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
          'Available Therapists',
          style: TextStyle(color: Colors.black, fontSize: 18),
        ),
      ),
      body: Column(
        children: [
          // Filter Summary
          Container(
            padding: const EdgeInsets.all(15),
            color: Colors.grey[100],
            child: Row(
              children: [
                Expanded(
                  child: Obx(() {
                    final type = homeController.selectedMassageType.value;
                    final date = homeController.selectedDate.value;
                    final search = homeController.searchQuery.value;
                    return Text(
                      [
                        if (search.isNotEmpty) '"$search"'
                        else type.isEmpty ? 'All massage types' : type,
                        if (date != null) DateFormat('MMM dd').format(date),
                        '${homeController.selectedDuration.value} min',
                      ].join(' • '),
                      style: const TextStyle(fontSize: 14),
                    );
                  }),
                ),
                TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Edit'),
                ),
              ],
            ),
          ),

          // Therapist List
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.therapists.isEmpty) {
                return const Center(
                  child: Text('No therapists available for your selection'),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(15),
                itemCount: controller.therapists.length,
                itemBuilder: (context, index) {
                  final therapist = controller.therapists[index];
                  return _buildTherapistCard(therapist, controller);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTherapistCard(TherapistProfile therapist, TherapistListController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 35,
                backgroundColor: Colors.grey[300],
                child: const Icon(Icons.person, size: 35, color: Colors.white),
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
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 5),
                        if (therapist.isApproved)
                          const Icon(Icons.verified, size: 18, color: Colors.blue),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        ...List.generate(
                          5,
                              (index) => Icon(
                            index < therapist.rating ? Icons.star : Icons.star_border,
                            size: 16,
                            color: Colors.amber,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${therapist.rating} (${therapist.totalBookings})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${therapist.yearsOfExperience} years experience',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          // Bio
          Text(
            therapist.bio,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 15),
          // Massage Types
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: therapist.massageTypes.take(3).map((type) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  type,
                  style: const TextStyle(fontSize: 12),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 15),
          // Distance and Book Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 5),
                  Text(
                    '${therapist.serviceRadius} km radius',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                onPressed: () {
                  print('therapist list screen book now called');
                  final controller = Get.put(TherapistProfileSessionController(),);
                  controller.fetchTherapist(therapist.uid);;
                  navigate(TherapistProfileScreen());
                  // navigate(BookSessionScreen(therapist: therapist, duration: therapist.pricing, price: price));
                },
                // onPressed: () => controller.bookTherapist(therapist),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1E3A5F),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Book Now',
                  style: TextStyle(fontSize: 14, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
