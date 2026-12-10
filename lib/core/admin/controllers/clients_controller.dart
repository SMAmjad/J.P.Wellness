

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../services/firebase_service.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class ClientsController extends GetxController {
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

  Future<void> deleteClient(String clientId, String clientName) async {
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Delete Client'),
        content: Text('Are you sure you want to delete $clientName?'),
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
        await _firebaseService.deleteClient(clientId);
        showAppSnack(
          'Success',
          'Client deleted successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } catch (e) {
        showAppSnack(
          'Error',
          'Failed to delete client',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    }
  }

  bool matchesFilter(Map<String, dynamic> data) {
    // Status filter
    if (selectedStatus.value != 'all') {
      final status = data['isActive'] == false ? 'inactive' : 'active';
      if (status != selectedStatus.value) {
        return false;
      }
    }

    // Search filter
    final query = searchQuery.value.trim().toLowerCase();
    if (query.isNotEmpty) {
      final name = (data['name'] ?? '').toString().toLowerCase();
      final email = (data['email'] ?? '').toString().toLowerCase();
      final phone = (data['phone'] ?? '').toString().toLowerCase();

      if (!name.contains(query) && !email.contains(query) && !phone.contains(query)) {
        return false;
      }
    }

    return true;
  }
}