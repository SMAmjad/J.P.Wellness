import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_home_screen.dart';

import '../../../core/models/data_models.dart';
import '../../../core/services/notification_service.dart';
import '../../../data/controllers/therapist_availability_controller.dart';
import '../../../data/controllers/user_controller.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

// Models
// class TherapistDetails {
//   String uid;
//   String name;
//   String email;
//   String phone;
//   String address;
//   String bio;
//   int yearsOfExperience;
//   int serviceRadius;
//   List<String> specialties;
//   bool isActive;
//   bool isApproved;
//   double rating;
//   int totalBookings;
//   String profileImage;
//   Map<String, int> pricing; // duration -> price
//
//   TherapistDetails({
//     required this.uid,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.address,
//     required this.bio,
//     required this.yearsOfExperience,
//     required this.serviceRadius,
//     required this.specialties,
//     required this.isActive,
//     required this.isApproved,
//     required this.rating,
//     required this.totalBookings,
//     this.profileImage = '',
//     required this.pricing,
//   });
//
//   factory TherapistDetails.fromFirestore(DocumentSnapshot doc) {
//     Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
//     return TherapistDetails(
//       uid: data['uid'] ?? '',
//       name: data['name'] ?? '',
//       email: data['email'] ?? '',
//       phone: data['phone'] ?? '',
//       address: data['address'] ?? '',
//       bio: data['bio'] ?? '',
//       yearsOfExperience: data['yearsOfExperience'] ?? 0,
//       serviceRadius: data['serviceRadius'] ?? 5,
//       specialties: List<String>.from(data['massageTypes'] ?? []),
//       isActive: data['isActive'] ?? true,
//       isApproved: data['isApproved'] ?? false,
//       rating: (data['rating'] ?? 0).toDouble(),
//       totalBookings: data['totalBookings'] ?? 0,
//       profileImage: data['profileImage'] ?? '',
//       pricing: Map<String, int>.from(data['pricing'] ?? {
//         '60': 100,
//         '90': 150,
//         '120': 200,
//       }),
//     );
//   }
// }

// Therapist Profile Controller
class TherapistProfileSessionController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Rx<TherapistProfile?> therapist = Rx<TherapistProfile?>(null);
  final RxBool isLoading = false.obs;
  final RxInt selectedDuration = 60.obs;

  // @override
  // void onInit() {
  //   super.onInit();
  //   fetchTherapist();
  // }

  Future<void> fetchTherapist(String therapistId) async {
    print('fetch therapist called');
    // String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    try {
      isLoading.value = true;
      DocumentSnapshot doc = await _firestore.collection('users').doc(therapistId).get();

      if (doc.exists) {
        print('fetchTherapist if chla hai');
        therapist.value = TherapistProfile.fromFirestore(doc);
      }
      else{
        print('fetchTherapist else chla hai');
      }
    } catch (e) {
      showAppSnack('Error', 'Failed to load therapist details');
    } finally {
      isLoading.value = false;
    }
  }

  void selectDuration(int duration) {
    selectedDuration.value = duration;
  }

  int getCurrentPrice() {
    if (therapist.value == null) return 0;
    return therapist.value!.pricing[selectedDuration.value.toString()] ?? 100;
  }

  void bookTherapist() {
    if (therapist.value == null) return;

    Get.to(() => BookSessionScreen(
      therapist: therapist.value!,
      duration: selectedDuration.value,
      price: getCurrentPrice(),
    ));
  }
}

// Book Session Controller
class BookSessionController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TherapistProfile therapist;
  final int duration;
  final int price;

  BookSessionController({
    required this.therapist,
    required this.duration,
    required this.price,
  });

  final RxString selectedMassageType = ''.obs;
  final Rx<DateTime> selectedDate = DateTime.now().obs;
  final Rx<TimeOfDay> selectedTime = TimeOfDay.now().obs;
  final RxString selectedLocationType = 'Home'.obs;
  final TextEditingController locationController = TextEditingController();
  final TextEditingController notesController = TextEditingController();
  final RxBool isBooking = false.obs;

  @override
  void onInit() {
    super.onInit();
    if (therapist.massageTypes.isNotEmpty) {
      selectedMassageType.value = therapist.massageTypes.first;
    }
    _prefillClientAddress();
  }

  final RxList<String> savedAddresses = <String>[].obs;

  Future<void> _prefillClientAddress() async {
    final uid = Get.find<UserController>().userUid.value;
    if (uid.isEmpty) return;
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      savedAddresses.value =
          List<String>.from(doc.data()?['savedAddresses'] ?? const []);
      final address = (doc.data()?['address'] ?? '') as String;
      if (address.isNotEmpty && locationController.text.isEmpty) {
        locationController.text = address;
      }
    } catch (_) {}
  }

  @override
  void onClose() {
    locationController.dispose();
    notesController.dispose();
    super.onClose();
  }

  void selectMassageType(String type) {
    selectedMassageType.value = type;
  }

  void selectLocationType(String type) {
    selectedLocationType.value = type;
  }

  Future<void> pickDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate.value,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) {
      selectedDate.value = picked;
    }
  }

  Future<void> pickTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: selectedTime.value,
    );
    if (picked != null) {
      selectedTime.value = picked;
    }
  }

  String getFormattedDate() {
    return DateFormat('MMM dd, yyyy').format(selectedDate.value);
  }

  String getFormattedTime() {
    final t = selectedTime.value;
    return DateFormat('h:mm a').format(DateTime(2000, 1, 1, t.hour, t.minute));
  }

  String getSummary() {
    return '${selectedMassageType.value} - ${getFormattedDate()} at ${getFormattedTime()} - ${selectedLocationType.value}';
  }

  Future<void> confirmAndPay() async {
    final UserController userController = Get.find<UserController>();
    String clientName = userController.userName.value;
    String clientId = userController.userUid.value;
    if (!validateBooking()) return;

    try {
      isBooking.value = true;

      final DateTime bookingDateTime = DateTime(
        selectedDate.value.year,
        selectedDate.value.month,
        selectedDate.value.day,
        selectedTime.value.hour,
        selectedTime.value.minute,
      );

      final problem = await _checkSlot(bookingDateTime);
      if (problem != null) {
        showAppSnack(
          'Time not available',
          problem,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
        return;
      }

      final bookingRef = await _firestore.collection('bookings').add({
        'therapistId': therapist.uid,
        'therapistName': therapist.name,
        'clientId': clientId,
        'clientName': clientName,
        'massageType': selectedMassageType.value,
        'date': Timestamp.fromDate(bookingDateTime),
        'duration': duration,
        'locationType': selectedLocationType.value,
        'location': locationController.text.trim(),
        'notes': notesController.text.trim(),
        'price': price,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await NotificationService.send(
        userId: therapist.uid,
        title: 'New booking request',
        body: '$clientName requested a ${selectedMassageType.value} massage on '
            '${NotificationService.when(bookingDateTime)}',
        bookingId: bookingRef.id,
      );

      showAppSnack(
        'Request sent',
        'Your booking is pending until ${therapist.name} confirms it.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );

      Get.offAll(() => ClientHomeScreenOne());
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to create booking: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isBooking.value = false;
    }
  }

  /// Null when the therapist can take a session at [start]; otherwise the
  /// reason they can't (in the past, outside working hours, or overlapping
  /// another of their pending/confirmed bookings).
  Future<String?> _checkSlot(DateTime start) async {
    if (start.isBefore(DateTime.now().add(const Duration(minutes: 30)))) {
      return 'Please choose a time at least 30 minutes from now';
    }

    final therapistDoc =
        await _firestore.collection('users').doc(therapist.uid).get();
    final hoursProblem =
        TherapistAvailability.check(therapistDoc.data(), start, duration);
    if (hoursProblem != null) return hoursProblem;

    final end = start.add(Duration(minutes: duration));
    final existing = await _firestore
        .collection('bookings')
        .where('therapistId', isEqualTo: therapist.uid)
        .get();
    for (final doc in existing.docs) {
      final data = doc.data();
      if (data['status'] != 'pending' && data['status'] != 'confirmed') continue;
      if (data['date'] is! Timestamp) continue;
      final otherStart = (data['date'] as Timestamp).toDate();
      final otherEnd =
          otherStart.add(Duration(minutes: (data['duration'] ?? 60) as int));
      if (start.isBefore(otherEnd) && otherStart.isBefore(end)) {
        return '${therapist.name} is already booked from '
            '${DateFormat('h:mm a').format(otherStart)} to '
            '${DateFormat('h:mm a').format(otherEnd)} that day';
      }
    }
    return null;
  }

  bool validateBooking() {
    if (selectedMassageType.value.isEmpty) {
      showAppSnack('Error', 'Please select a massage type');
      return false;
    }
    if (locationController.text.trim().isEmpty) {
      showAppSnack('Error', 'Please enter a location');
      return false;
    }
    return true;
  }
}

// Therapist Profile Screen
class TherapistProfileScreen extends StatelessWidget {
  static const String routeName = "/therapist-profile";

  const TherapistProfileScreen({Key? key,}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TherapistProfileSessionController(),);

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
          'Therapist Profile',
          style: TextStyle(color: Colors.black, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.therapist.value == null) {
          return const Center(child: Text('Therapist not found'));
        }

        final therapist = controller.therapist.value!;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Profile Picture
                CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: therapist.profileImage.isNotEmpty
                      ? NetworkImage(therapist.profileImage)
                      : null,
                  child: therapist.profileImage.isEmpty
                      ? const Icon(Icons.person, size: 60, color: Colors.white)
                      : null,
                ),
                const SizedBox(height: 20),

                // Name
                Text(
                  therapist.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),

                // Status and Rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Text(
                        'AVAILABLE NOW',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 5),
                    Text(
                      therapist.rating.toString(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Bio
                Text(
                  therapist.bio,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 25),

                // Specialties
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Specialties',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: therapist.massageTypes.map((specialty) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        specialty,
                        style: const TextStyle(fontSize: 14),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 25),

                // Service Area
                Align(
                  alignment: Alignment.centerLeft,
                  child: Row(
                    children: [
                      const Text(
                        'Can travel to: ',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${therapist.serviceRadius}km radius around Manhattan',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Price Section
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Price',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 15),

                // Duration Selection
                Obx(() => Row(
                  children: therapist.pricing.keys.map((duration) {
                    final durationInt = int.parse(duration);
                    final isSelected = controller.selectedDuration.value == durationInt;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => controller.selectDuration(durationInt),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isSelected ? Colors.black : Colors.white,
                              border: Border.all(
                                color: isSelected ? Colors.black : Colors.grey[300]!,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                '$duration min',
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                )),
                const SizedBox(height: 20),

                // Price Display
                Obx(() => Text(
                  '\$${controller.getCurrentPrice()}',
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                )),
                const SizedBox(height: 30),

                // Book Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: controller.bookTherapist,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A5F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Book This Therapist',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
      bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 1),
    );
  }
}

// Book Session Screen
class BookSessionScreen extends StatelessWidget {
  final TherapistProfile therapist;
  final int duration;
  final int price;

  const BookSessionScreen({
    Key? key,
    required this.therapist,
    required this.duration,
    required this.price,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(
      BookSessionController(
        therapist: therapist,
        duration: duration,
        price: price,
      ),
    );

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              const Text(
                'Book a Session',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Tell us how, when, and where.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 30),

              // Choose Massage Type
              const Text(
                'Choose Massage Type',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Obx(() => Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: controller.selectedMassageType.value.isEmpty
                        ? null
                        : controller.selectedMassageType.value,
                    hint: const Text('Select massage type'),
                    items: therapist.massageTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        controller.selectMassageType(value);
                      }
                    },
                  ),
                ),
              )),
              const SizedBox(height: 20),

              // Pick Date & Time
              const Text(
                'Pick Date & Time',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Obx(() => GestureDetector(
                      onTap: () => controller.pickDate(context),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Text(
                              controller.getFormattedDate(),
                              style: const TextStyle(fontSize: 14),
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    )),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Obx(() => GestureDetector(
                      onTap: () => controller.pickTime(context),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Text(
                              controller.getFormattedTime(),
                              style: const TextStyle(fontSize: 14),
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                    )),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Select Location Type
              const Text(
                'Select Location Type',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              Obx(() => Row(
                children: [
                  Expanded(
                    child: _buildLocationTypeButton(
                      icon: Icons.home,
                      label: 'Home',
                      isSelected: controller.selectedLocationType.value == 'Home',
                      onTap: () => controller.selectLocationType('Home'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildLocationTypeButton(
                      icon: Icons.hotel,
                      label: 'Hotel',
                      isSelected: controller.selectedLocationType.value == 'Hotel',
                      onTap: () => controller.selectLocationType('Hotel'),
                    ),
                  ),
                ],
              )),
              const SizedBox(height: 15),

              // Location Address
              TextField(
                controller: controller.locationController,
                decoration: InputDecoration(
                  hintText: 'Address for the session',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(15),
                ),
              ),
              Obx(() => controller.savedAddresses.isEmpty
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: controller.savedAddresses
                            .map((a) => ActionChip(
                                  avatar: const Icon(Icons.location_on_outlined, size: 16),
                                  label: Text(a, overflow: TextOverflow.ellipsis),
                                  onPressed: () => controller.locationController.text = a,
                                ))
                            .toList(),
                      ),
                    )),
              const SizedBox(height: 20),

              // Notes (Optional)
              const Text(
                'Notes (Optional)',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller.notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Any special instructions?',
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.all(15),
                ),
              ),
              const SizedBox(height: 20),

              // Summary
              Obx(() => Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  controller.getSummary(),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )),
              const SizedBox(height: 25),

              // Confirm & Pay Button
              Obx(() => SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: controller.isBooking.value ? null : controller.confirmAndPay,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD4AF37),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: controller.isBooking.value
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    'Confirm',
                    // 'Confirm & Pay',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationTypeButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey[200] : Colors.white,
          border: Border.all(
            color: isSelected ? Colors.black : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? Colors.black : Colors.grey[600],
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.black : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
