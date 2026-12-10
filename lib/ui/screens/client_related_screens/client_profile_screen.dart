import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:jp_wellness/ui/screens/client_related_screens/client_session_history_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/custom_widgets.dart';
import '../../../data/controllers/client_profile_controller.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

// Client Profile Screen
class ClientProfileScreen extends StatelessWidget {
  static const String routeName = "/client-profile";
  const ClientProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ClientProfileController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Profile',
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
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Profile Picture
              Stack(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: controller.profile.value!.profileImage.isNotEmpty
                        ? NetworkImage(controller.profile.value!.profileImage)
                        : null,
                    child: controller.profile.value!.profileImage.isEmpty
                        ? const Icon(Icons.person, size: 50, color: Colors.white)
                        : null,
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
              const SizedBox(height: 15),

              // Name
              Text(
                controller.profile.value!.name,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),

              // Email
              Text(
                controller.profile.value!.email,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),

              // Edit Profile Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.to(() => const ClientEditProfileScreen()),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Edit Profile',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // Account Section
              _buildSectionHeader('ACCOUNT'),
              // _buildMenuItem(
              //   icon: Icons.payment,
              //   title: 'Payment Methods',
              //   onTap: () {
              //     // Navigate to payment methods screen
              //   },
              // ),
              _buildMenuItem(
                icon: Icons.location_on,
                title: 'Saved Addresses',
                onTap: () => Get.to(() => const SavedAddressesScreen()),
              ),
              _buildMenuItem(
                icon: Icons.history,
                title: 'Booking History',
                onTap: () {
                  navigate(ClientSessionHistoryScreen());
                  // Navigate to booking history screen
                },
              ),
              const SizedBox(height: 20),

              // Settings Section
              _buildSectionHeader('SETTINGS'),
              _buildSwitchItem(
                icon: Icons.notifications,
                title: 'Notifications',
                value: controller.notificationsEnabled.value,
                onChanged: controller.setNotifications,
              ),
              _buildMenuItem(
                icon: Icons.lock,
                title: 'Change Password',
                onTap: () => showChangePasswordDialog(controller),
              ),
              _buildMenuItem(
                icon: Icons.help,
                title: 'Help & Support',
                onTap: showHelpAndSupport,
              ),
              const SizedBox(height: 30),

              // Log Out Button
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: customLogoutButton()),
              // customLogoutButton(),
              const SizedBox(height: 30),
            ],
          ),
        );
      }),
      bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 2),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[600],
            letterSpacing: 0.5,
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16),
      ),
      subtitle: subtitle != null
          ? Text(
        subtitle,
        style: TextStyle(fontSize: 14, color: Colors.grey[600]),
      )
          : null,
      trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildSwitchItem({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.black,
      ),
    );
  }

}

/// Support contact shown from Help & Support.
const String kSupportEmail = 'shkmamjad@gmail.com';

void showHelpAndSupport() {
  Get.dialog(
    AlertDialog(
      title: const Text('Help & Support'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Questions about a booking, your account or a payment? '
              'Email us and we\'ll get back to you as soon as possible.'),
          SizedBox(height: 12),
          SelectableText(
            kSupportEmail,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ElevatedButton(
          onPressed: () async {
            final uri = Uri(
              scheme: 'mailto',
              path: kSupportEmail,
              query: 'subject=JP Wellness support',
            );
            final opened = await launchUrl(uri);
            if (!opened) {
              Get.back();
              showAppSnack('No email app', 'Please write to $kSupportEmail',
                  snackPosition: SnackPosition.BOTTOM);
            }
          },
          child: const Text('Email us'),
        ),
      ],
    ),
  );
}

void showChangePasswordDialog(ClientProfileController controller) {
  final current = TextEditingController();
  final next = TextEditingController();
  final confirm = TextEditingController();
  final saving = false.obs;
  final error = RxnString();

  Future<void> submit() async {
    if (next.text != confirm.text) {
      error.value = 'New passwords do not match';
      return;
    }
    saving.value = true;
    error.value = await controller.changePassword(current.text, next.text);
    saving.value = false;
    if (error.value == null) {
      Get.back();
      showAppSnack('Password changed', 'Use your new password next time you log in',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    }
  }

  Get.dialog(
    AlertDialog(
      title: const Text('Change Password'),
      content: Obx(() => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: current,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Current password'),
              ),
              TextField(
                controller: next,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'New password'),
              ),
              TextField(
                controller: confirm,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Confirm new password'),
              ),
              if (error.value != null) ...[
                const SizedBox(height: 12),
                Text(error.value!, style: const TextStyle(color: Colors.red)),
              ],
            ],
          )),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
        Obx(() => ElevatedButton(
              onPressed: saving.value ? null : submit,
              child: Text(saving.value ? 'Saving...' : 'Change'),
            )),
      ],
    ),
  );
}

/// Lets the client keep a list of addresses to pick from when booking.
class SavedAddressesScreen extends StatelessWidget {
  const SavedAddressesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ClientProfileController>();
    final input = TextEditingController();

    Future<void> add() async {
      await controller.addAddress(input.text);
      input.clear();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text('Saved Addresses',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: input,
                    decoration: InputDecoration(
                      hintText: 'Add a new address',
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => add(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: add,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E3A5F),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  child: const Text('Add', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ),
          Expanded(
            child: Obx(() {
              // Rebuild whenever the profile (and so its address list) changes.
              controller.profile.value;
              final addresses = controller.savedAddresses;
              if (addresses.isEmpty) {
                return Center(
                  child: Text('No saved addresses yet',
                      style: TextStyle(fontSize: 16, color: Colors.grey[600])),
                );
              }
              return ListView.separated(
                itemCount: addresses.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) => ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(addresses[index]),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Remove',
                    onPressed: () => controller.removeAddress(addresses[index]),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// Client Edit Profile Screen
class ClientEditProfileScreen extends StatelessWidget {
  const ClientEditProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ClientProfileController>();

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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture
              Center(
                child: Stack(
                  children: [
                    Obx(() => CircleAvatar(
                      radius: 50,
                      backgroundColor: Colors.grey[300],
                      backgroundImage: controller.profile.value!.profileImage.isNotEmpty
                          ? NetworkImage(controller.profile.value!.profileImage)
                          : null,
                      child: controller.profile.value!.profileImage.isEmpty
                          ? const Icon(Icons.person, size: 50, color: Colors.white)
                          : null,
                    )),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          // Implement image picker
                          showAppSnack('Info', 'Image picker functionality');
                        },
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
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

              // Email
              _buildLabel('Email'),
              // The login email can't be changed from here.
              _buildTextField(
                controller.emailController,
                keyboardType: TextInputType.emailAddress,
                readOnly: true,
              ),
              const SizedBox(height: 20),

              // Phone Number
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
                maxLines: 3,
              ),
              const SizedBox(height: 30),

              // Save Button
              Obx(() => SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: (){
                    controller.isSaving.value ? null : controller.updateProfile(context);
                  },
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
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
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
        bool readOnly = false,
      }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      readOnly: readOnly,
      style: readOnly ? TextStyle(color: Colors.grey[600]) : null,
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
}

// Usage Example
void main() {
  runApp(GetMaterialApp(
    home: const ClientProfileScreen(),
    debugShowCheckedModeBanner: false,
    getPages: [
      GetPage(name: '/login', page: () => Container()), // Add your login page
    ],
  ));
}
