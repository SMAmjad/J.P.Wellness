
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/firebase_service.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class TherapistsController extends GetxController {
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

  Future<void> approveTherapist(String therapistId, String therapistName) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Approve Therapist'),
        content: Text('Are you sure you want to approve $therapistName?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
            ),
            child: const Text('Approve'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firebaseService.approveTherapist(therapistId);
        showAppSnack(
          'Success',
          'Therapist approved successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        showAppSnack(
          'Error',
          'Failed to approve therapist',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> rejectTherapist(String therapistId, String therapistName) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Reject Therapist'),
        content: Text('Are you sure you want to reject $therapistName?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firebaseService.rejectTherapist(therapistId);
        showAppSnack(
          'Success',
          'Therapist rejected',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      } catch (e) {
        showAppSnack(
          'Error',
          'Failed to reject therapist',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> deleteTherapist(String therapistId, String therapistName) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Therapist'),
        content: Text('Are you sure you want to delete $therapistName?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _firebaseService.deleteTherapist(therapistId);
        showAppSnack(
          'Success',
          'Therapist deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        showAppSnack(
          'Error',
          'Failed to delete therapist',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  /// pending / approved / rejected, derived from the flags the app stores
  /// (rejecting sets isApproved=false and isActive=false).
  static String statusOf(Map<String, dynamic> data) {
    if (data['isActive'] == false) return 'rejected';
    return data['isApproved'] == true ? 'approved' : 'pending';
  }

  bool matchesFilter(Map<String, dynamic> data) {
    // Status filter
    if (selectedStatus.value != 'all') {
      if (statusOf(data) != selectedStatus.value) {
        return false;
      }
    }

    // Search filter
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      final name = (data['name'] ?? '').toString().toLowerCase();
      final email = (data['email'] ?? '').toString().toLowerCase();
      final types = ((data['massageTypes'] as List?) ?? const [])
          .join(' ')
          .toLowerCase();

      if (!name.contains(query) && !email.contains(query) && !types.contains(query)) {
        return false;
      }
    }

    return true;
  }
}
