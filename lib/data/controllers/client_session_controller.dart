// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../../core/models/data_models.dart';
//
// class ClientSessionsController extends GetxController {
//   final selectedTab = 0.obs;
//   final sessions = <Session>[].obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     loadSessions();
//   }
//
//   void loadSessions() {
//     sessions.value = [
//       Session(
//         therapistName: 'Emma Preston',
//         country: 'Swedish',
//         profileImage: 'assets/emma.jpg',
//         dateTime: DateTime(2024, 5, 15, 10, 0),
//         isPast: true,
//       ),
//       Session(
//         therapistName: 'Emma Preston',
//         country: 'Swedish',
//         profileImage: 'assets/emma.jpg',
//         dateTime: DateTime(2024, 5, 15, 10, 0),
//         isPast: true,
//       ),
//       Session(
//         therapistName: 'Emma Preston',
//         country: 'Swedish',
//         profileImage: 'assets/emma.jpg',
//         dateTime: DateTime(2024, 5, 17, 4, 23),
//         isPast: true,
//       ),
//       Session(
//         therapistName: 'Emma Preston',
//         country: 'Swedish',
//         profileImage: 'assets/emma.jpg',
//         dateTime: DateTime(2024, 5, 17, 10, 25),
//         isPast: true,
//       ),
//       Session(
//         therapistName: 'Emma Preston',
//         country: 'Swedish',
//         profileImage: 'assets/emma.jpg',
//         dateTime: DateTime(2024, 5, 17, 10, 25),
//         canRebook: false,
//         isPast: false,
//       ),
//     ];
//   }
//
//   void changeTab(int index) => selectedTab.value = index;
//
//   List<Session> get filteredSessions {
//     if (selectedTab.value == 0) {
//       return sessions.where((s) => !s.isPast).toList();
//     }
//     return sessions.where((s) => s.isPast).toList();
//   }
// }

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:jp_wellness/data/controllers/user_controller.dart';
import '../../../core/models/data_models.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/book_session_screen.dart';
import 'package:jp_wellness/data/controllers/rating_controller.dart';
import 'package:jp_wellness/core/services/notification_service.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class ClientSessionsController extends GetxController {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final RxList<SessionModel> sessions = <SessionModel>[].obs;
  final RxBool isLoading = RxBool(true);
  final RxString selectedTab = 'Upcoming'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchSessions();
  }

  Future<void> fetchSessions() async {
    final UserController userController = Get.find<UserController>();
    String clientId = userController.userUid.value;


    try {
      isLoading.value = true;

      final querySnapshot = await _firestore
          .collection('bookings')
          .where('clientId', isEqualTo: clientId)
          .get();

      List<SessionModel> fetchedSessions = [];

      for (var doc in querySnapshot.docs) {
        final data = doc.data();

        // Fetch therapist details
        String therapistName = 'Unknown Therapist';
        String therapistImage = 'https://via.placeholder.com/150';

        try {
          final therapistDoc = await _firestore
              .collection('users')
              .doc(data['therapistId'])
              .get();

          if (therapistDoc.exists) {
            final therapistData = therapistDoc.data();
            therapistName = therapistData?['name'] ?? therapistData?['displayName'] ?? 'Unknown Therapist';
            therapistImage = therapistData?['photoURL'] ?? therapistData?['profileImage'] ?? 'https://via.placeholder.com/150';
          }
        } catch (e) {
          print('Error fetching therapist data: $e');
        }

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
          clientName: therapistName,
          clientImage: therapistImage,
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

      fetchedSessions.sort((a, b) => b.date.compareTo(a.date));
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

  void setTab(String tab) {
    selectedTab.value = tab;
  }

  List<SessionModel> get upcomingSessions {
    final now = DateTime.now();
    return sessions.where((session) {
      return session.date.isAfter(now) &&
          (session.status == 'confirmed' || session.status == 'pending');
    }).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<SessionModel> get pastSessions {
    final upcomingIds = upcomingSessions.map((s) => s.id).toSet();
    return sessions.where((s) => !upcomingIds.contains(s.id)).toList();
  }

  List<SessionModel> get filteredSessions {
    if (selectedTab.value == 'Upcoming') {
      return upcomingSessions;
    } else {
      return pastSessions;
    }
  }

  /// Opens the same therapist's profile so the client can book them again.
  Future<void> rebookSession(SessionModel session) async {
    if (session.therapistId.isEmpty) {
      showAppSnack(
        'Unavailable',
        'This therapist could not be found',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final profileController = Get.put(TherapistProfileSessionController());
    profileController.fetchTherapist(session.therapistId);
    Get.to(() => const TherapistProfileScreen());
  }

  void rateSession(SessionModel session) {
    Get.to(() => RateSessionScreen(session: session));
  }

  Future<void> cancelSession(String sessionId) async {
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

        final session = sessions.firstWhereOrNull((s) => s.id == sessionId);
        if (session != null) {
          await NotificationService.send(
            userId: session.therapistId,
            title: 'Booking cancelled',
            body: '${Get.find<UserController>().userName.value} cancelled their '
                '${session.sessionType} session on '
                '${NotificationService.when(session.date)}',
            bookingId: sessionId,
          );
        }

        showAppSnack(
          'Success',
          'Session cancelled successfully',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        await fetchSessions();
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