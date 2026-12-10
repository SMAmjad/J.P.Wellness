//
// import 'package:get/get.dart';
// import 'package:flutter/material.dart';
// import '../../core/models/data_models.dart';
// import '../../ui/screens/therapist_related_screens/therapist_dashboard_screen.dart';
//
// class TherapistSessionsController extends GetxController {
//   final sessions = <SessionModel>[].obs;
//   final isLoading = false.obs;
//   final selectedFilter = 'All'.obs;
//   final filterOptions = ['All', 'Today', 'This Week', 'This Month'];
//
//   @override
//   void onInit() {
//     super.onInit();
//     loadSessions();
//   }
//
//   Future<void> loadSessions() async {
//     isLoading.value = true;
//
//     // Simulate API call
//     await Future.delayed(const Duration(seconds: 1));
//
//     final now = DateTime.now();
//     sessions.value = [
//       SessionModel(
//         id: 1,
//         clientName: 'Jane D.',
//         clientImage: 'https://i.pravatar.cc/150?img=1',
//         sessionType: 'Swedish',
//         duration: 60,
//         dateTime: DateTime(now.year, now.month, now.day + 1, 12, 0),
//         location: 'Hotel',
//         status: 'upcoming',
//         amount: 120.0,
//       ),
//       SessionModel(
//         id: 2,
//         clientName: 'Michael S.',
//         clientImage: 'https://i.pravatar.cc/150?img=3',
//         sessionType: 'Deep Tissue',
//         duration: 90,
//         dateTime: DateTime(now.year, now.month, now.day + 1, 14, 30),
//         location: 'Home',
//         status: 'upcoming',
//         amount: 150.0,
//       ),
//       SessionModel(
//         id: 3,
//         clientName: 'Sarah W.',
//         clientImage: 'https://i.pravatar.cc/150?img=5',
//         sessionType: 'Prenatal',
//         duration: 60,
//         dateTime: DateTime(now.year, now.month, now.day + 1, 16, 0),
//         location: 'Hotel',
//         status: 'upcoming',
//         amount: 130.0,
//       ),
//       SessionModel(
//         id: 4,
//         clientName: 'Robert K.',
//         clientImage: 'https://i.pravatar.cc/150?img=8',
//         sessionType: 'Sports Massage',
//         duration: 75,
//         dateTime: DateTime(now.year, now.month, now.day + 2, 10, 0),
//         location: 'Home',
//         status: 'upcoming',
//         amount: 140.0,
//       ),
//       SessionModel(
//         id: 5,
//         clientName: 'Emily R.',
//         clientImage: 'https://i.pravatar.cc/150?img=9',
//         sessionType: 'Swedish',
//         duration: 60,
//         dateTime: DateTime(now.year, now.month, now.day + 2, 13, 30),
//         location: 'Hotel',
//         status: 'upcoming',
//         amount: 120.0,
//       ),
//       SessionModel(
//         id: 6,
//         clientName: 'David L.',
//         clientImage: 'https://i.pravatar.cc/150?img=12',
//         sessionType: 'Deep Tissue',
//         duration: 90,
//         dateTime: DateTime(now.year, now.month, now.day + 3, 11, 0),
//         location: 'Home',
//         status: 'upcoming',
//         amount: 150.0,
//       ),
//       SessionModel(
//         id: 7,
//         clientName: 'Lisa M.',
//         clientImage: 'https://i.pravatar.cc/150?img=10',
//         sessionType: 'Relaxation',
//         duration: 60,
//         dateTime: DateTime(now.year, now.month, now.day + 4, 15, 0),
//         location: 'Hotel',
//         status: 'upcoming',
//         amount: 110.0,
//       ),
//     ];
//
//     isLoading.value = false;
//   }
//
//   List<SessionModel> get filteredSessions {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final endOfWeek = today.add(const Duration(days: 7));
//     final endOfMonth = DateTime(now.year, now.month + 1, 0);
//
//     switch (selectedFilter.value) {
//       case 'Today':
//         return sessions.where((s) {
//           final sessionDate = DateTime(s.dateTime.year, s.dateTime.month, s.dateTime.day);
//           return sessionDate.isAtSameMomentAs(today);
//         }).toList();
//       case 'This Week':
//         return sessions.where((s) => s.dateTime.isBefore(endOfWeek)).toList();
//       case 'This Month':
//         return sessions.where((s) => s.dateTime.isBefore(endOfMonth)).toList();
//       default:
//         return sessions;
//     }
//   }
//
//   void setFilter(String filter) {
//     selectedFilter.value = filter;
//   }
//
//   Future<void> refreshSessions() async {
//     await loadSessions();
//   }
//
//   void viewSessionDetails(SessionModel session) {
//     Get.to(() => SessionDetailScreen(session: session));
//   }
//
//   void cancelSession(int sessionId) {
//     Get.dialog(
//       AlertDialog(
//         title: const Text('Cancel Session'),
//         content: const Text('Are you sure you want to cancel this session?'),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: const Text('No'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Get.back();
//               // Simulate API call
//               await Future.delayed(const Duration(milliseconds: 500));
//               sessions.removeWhere((s) => s.id == sessionId);
//               showAppSnack(
//                 'Success',
//                 'Session cancelled successfully',
//                 snackPosition: SnackPosition.BOTTOM,
//               );
//             },
//             child: const Text('Yes', style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:jp_wellness/data/controllers/user_controller.dart';
import '../../../core/models/data_models.dart';
import '../../ui/screens/therapist_related_screens/therapist_dashboard_screen.dart';
import 'package:intl/intl.dart';
import 'therapist_availability_controller.dart';
import '../../core/services/notification_service.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';


class TherapistSessionsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxList<SessionModel> sessions = <SessionModel>[].obs;
  final RxBool isLoading = RxBool(true);
  final RxString selectedFilter = 'All'.obs;
  final filterOptions = ['All', 'Pending', 'Confirmed', 'Completed', 'Cancelled'];

  // Replace with actual therapist ID from authentication

  @override
  void onInit() {
    super.onInit();
    fetchSessions();
  }

  Future<void> fetchSessions() async {
    final UserController userController = Get.find<UserController>();
    String therapistId = userController.userUid.value;

    try {
      isLoading.value = true;

      // Fetch bookings for this therapist
      final querySnapshot = await _firestore
          .collection('bookings')
          .where('therapistId', isEqualTo: therapistId)
          .get();

      // Convert to SessionModel objects
      List<SessionModel> fetchedSessions = [];

      for (var doc in querySnapshot.docs) {
        final data = doc.data();

        // Fetch client details
        String clientName = 'Unknown Client';
        // String clientImage = 'https://via.placeholder.com/150';

        try {
          final clientDoc = await _firestore
              .collection('users')
              .doc(data['clientId'])
              .get();

          if (clientDoc.exists) {
            final clientData = clientDoc.data();
            clientName = clientData?['name'] ?? clientData?['displayName'] ?? 'Unknown Client';
            // clientImage = clientData?['photoURL'] ?? clientData?['profileImage'] ?? 'https://via.placeholder.com/150';
          }
        } catch (e) {
          print('Error fetching client data: $e');
        }

        // Parse date
        DateTime sessionDate;
        if (data['date'] is Timestamp) {
          sessionDate = (data['date'] as Timestamp).toDate();
        } else if (data['date'] is String) {
          sessionDate = DateTime.parse(data['date']);
        } else {
          sessionDate = DateTime.now();
        }

        fetchedSessions.add(SessionModel(
          id: doc.id,
          clientId: data['clientId'] ?? '',
          clientName: clientName,
          clientImage: '',
          sessionType: data['massageType'] ?? 'Unknown Type',
          date: sessionDate,
          duration: data['duration'] ?? 60,
          location: data['locationType'] ?? 'Home',
          locationAddress: data['location'] ?? '',
          amount: (data['price'] ?? 0).toDouble(),
          status: data['status'] ?? 'pending',
          notes: data['notes'] ?? '',
          therapistId: data['therapistId'] ?? '',
          rating: (data['rating'] as num?)?.toInt(),
        ));
      }

      // Sort by date locally
      fetchedSessions.sort((a, b) => a.date.compareTo(b.date));

      sessions.value = fetchedSessions;
    } catch (e) {
      print('Error fetching sessions: $e');
      showAppSnack(
        'Error',
        'Failed to load sessions: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshSessions() async {
    await fetchSessions();
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
  }

  List<SessionModel> get filteredSessions {
    if (selectedFilter.value == 'All') {
      return sessions;
    }

    return sessions.where((session) {
      return session.status.toLowerCase() == selectedFilter.value.toLowerCase();
    }).toList();
  }

  void viewSessionDetails(SessionModel session) {
    Get.to(() => SessionDetailScreen(session: session));
  }

  /// Tells the client of [sessionId] what the therapist just did.
  Future<void> _notifyClient(
    String sessionId,
    String title,
    String Function(SessionModel s, String therapist) body,
  ) async {
    final session = sessions.firstWhereOrNull((s) => s.id == sessionId);
    if (session == null) return;
    final therapist = Get.find<UserController>().userName.value;
    await NotificationService.send(
      userId: session.clientId,
      title: title,
      body: body(session, therapist),
      bookingId: sessionId,
    );
  }

  /// Average of the star ratings clients gave this therapist, or null if
  /// nobody has rated a session yet.
  double? get averageRating {
    final rated = sessions.where((s) => s.rating != null).toList();
    if (rated.isEmpty) return null;
    return rated.map((s) => s.rating!).reduce((a, b) => a + b) / rated.length;
  }

  Future<void> markCompleted(String sessionId) async {
    try {
      await _firestore.collection('bookings').doc(sessionId).update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _notifyClient(sessionId, 'How was your session?',
          (s, t) => 'Your ${s.sessionType} session with $t is complete. '
              'Rate it from Booking History.');
      Get.back();
      showAppSnack(
        'Completed',
        'Session marked as completed',
        backgroundColor: Colors.blue,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      await fetchSessions();
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to update session. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Lets the therapist move a confirmed session to a new date and time
  /// within their working hours, without clashing with other bookings.
  Future<void> rescheduleSession(BuildContext context, SessionModel session) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: session.date.isAfter(now) ? session.date : now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (pickedDate == null || !context.mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(session.date),
    );
    if (pickedTime == null) return;

    final newStart = DateTime(pickedDate.year, pickedDate.month, pickedDate.day,
        pickedTime.hour, pickedTime.minute);

    String? problem;
    if (newStart.isBefore(now)) {
      problem = 'Please choose a future time';
    } else {
      final me = await _firestore.collection('users').doc(session.therapistId).get();
      problem = TherapistAvailability.check(me.data(), newStart, session.duration);
    }
    if (problem == null) {
      final newEnd = newStart.add(Duration(minutes: session.duration));
      for (final other in sessions) {
        if (other.id == session.id) continue;
        if (other.status != 'pending' && other.status != 'confirmed') continue;
        final otherEnd = other.date.add(Duration(minutes: other.duration));
        if (newStart.isBefore(otherEnd) && other.date.isBefore(newEnd)) {
          problem = 'You already have a session with ${other.clientName} at ${other.formattedTime}';
          break;
        }
      }
    }
    if (problem != null) {
      showAppSnack('Cannot reschedule', problem,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white);
      return;
    }

    try {
      await _firestore.collection('bookings').doc(session.id).update({
        'date': Timestamp.fromDate(newStart),
        'rescheduledAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _notifyClient(session.id, 'Session rescheduled',
          (s, t) => '$t moved your ${s.sessionType} session to '
              '${NotificationService.when(newStart)}');
      Get.back();
      showAppSnack(
        'Rescheduled',
        'Session moved to ${DateFormat('MMM d, h:mm a').format(newStart)}',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      await fetchSessions();
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to reschedule. Please try again.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> acceptSession(String sessionId) async {
    try {
      await _firestore.collection('bookings').doc(sessionId).update({
        'status': 'confirmed',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _notifyClient(sessionId, 'Booking confirmed',
          (s, t) => '$t confirmed your ${s.sessionType} session on '
              '${NotificationService.when(s.date)}');

      Get.back(); // Close the detail screen
      showAppSnack(
        'Success',
        'Session accepted successfully',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

      await fetchSessions(); // Refresh the list
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to accept session: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> declineSession(String sessionId) async {
    try {
      await _firestore.collection('bookings').doc(sessionId).update({
        'status': 'cancelled',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      await _notifyClient(sessionId, 'Booking declined',
          (s, t) => '$t can\'t take your ${s.sessionType} session on '
              '${NotificationService.when(s.date)}. Please book another time.');

      Get.back(); // Close the detail screen
      showAppSnack(
        'Declined',
        'Session request declined',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

      await fetchSessions(); // Refresh the list
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to decline session: ${e.toString()}',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> cancelSession(String sessionId) async {
    // Show confirmation dialog
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Cancel Session'),
        content: const Text('Are you sure you want to cancel this session?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text('Yes', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firestore.collection('bookings').doc(sessionId).update({
          'status': 'cancelled',
          'updatedAt': FieldValue.serverTimestamp(),
        });
        await _notifyClient(sessionId, 'Session cancelled',
            (s, t) => '$t cancelled your ${s.sessionType} session on '
                '${NotificationService.when(s.date)}');

        Get.back(); // Close the detail screen
        showAppSnack(
          'Success',
          'Session cancelled successfully',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        await fetchSessions(); // Refresh the list
      } catch (e) {
        showAppSnack(
          'Error',
          'Failed to cancel session: ${e.toString()}',
          backgroundColor: Colors.red,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }
}