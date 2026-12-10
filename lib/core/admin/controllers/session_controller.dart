
// lib/app/modules/sessions/sessions_controller.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/firebase_service.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class SessionsController extends GetxController {
  final FirebaseAdminService _firebaseService = Get.find<FirebaseAdminService>();

  final searchController = TextEditingController();
  final searchQuery = ''.obs;
  final selectedStatus = 'all'.obs;

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query.toLowerCase();
  }

  void updateStatusFilter(String status) {
    selectedStatus.value = status;
  }

  Future<void> updateSessionStatus(String sessionId, String newStatus, String sessionInfo) async {
    try {
      await _firebaseService.updateSessionStatus(sessionId, newStatus);
      showAppSnack(
        'Success',
        'Session status updated to $newStatus',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      showAppSnack(
        'Error',
        'Failed to update session status',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  Future<void> deleteSession(String sessionId, String sessionInfo) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Session'),
        content: Text('Are you sure you want to delete this session?\n\n$sessionInfo'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firebaseService.deleteSession(sessionId);
        showAppSnack(
          'Success',
          'Session deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        showAppSnack(
          'Error',
          'Failed to delete session',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  bool matchesFilter(Map<String, dynamic> data) {
    if (selectedStatus.value != 'all') {
      final status = data['status'] ?? 'pending';
      if (status != selectedStatus.value) return false;
    }

    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      final haystack = [
        data['clientName'],
        data['therapistName'],
        data['massageType'],
        data['location'],
      ].map((v) => (v ?? '').toString().toLowerCase()).join(' ');

      if (!haystack.contains(query)) {
        return false;
      }
    }

    return true;
  }
}


// lib/app/modules/sessions/sessions_binding.dart
// import 'package:get/get.dart';
// import 'package:therapy_admin_app/app/modules/sessions/sessions_controller.dart';

class SessionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SessionsController>(() => SessionsController());
  }
}