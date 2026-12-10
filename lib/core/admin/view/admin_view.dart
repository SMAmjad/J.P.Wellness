//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// import '../../services/firebase_service.dart';
// import '../controllers/admin_controller.dart';
//
// class DashboardView extends StatefulWidget {
//   const DashboardView({super.key});
//
//   @override
//   State<DashboardView> createState() => _DashboardViewState();
// }
//
// class _DashboardViewState extends State<DashboardView> {
//   final controller = Get.put(DashboardController());
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//       appBar: AppBar(
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Admin Dashboard',
//               style: TextStyle(fontWeight: FontWeight.bold),
//             ),
//             Obx(() => Text(
//               controller.adminEmail,
//               style: const TextStyle(fontSize: 12),
//             )),
//           ],
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: controller.loadStatistics,
//             tooltip: 'Refresh',
//           ),
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () => _showLogoutDialog(context),
//             tooltip: 'Logout',
//           ),
//         ],
//       ),
//       body: RefreshIndicator(
//         onRefresh: controller.loadStatistics,
//         child: SingleChildScrollView(
//           physics: const AlwaysScrollableScrollPhysics(),
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Statistics Cards
//               Obx(() => _buildStatisticsGrid()),
//               const SizedBox(height: 24),
//
//               // Quick Actions
//               _buildQuickActions(context),
//               const SizedBox(height: 24),
//
//               // Pending Therapist Approvals
//               _buildPendingApprovals(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStatisticsGrid() {
//     return GridView.count(
//       crossAxisCount: 2,
//       crossAxisSpacing: 16,
//       mainAxisSpacing: 16,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       childAspectRatio: 1.3,
//       children: [
//         _buildStatCard(
//           'Total Clients',
//           controller.statistics['totalClients']?.toString() ?? '0',
//           Icons.people,
//           Colors.blue,
//         ),
//         _buildStatCard(
//           'Total Therapists',
//           controller.statistics['totalTherapists']?.toString() ?? '0',
//           Icons.medical_services,
//           Colors.green,
//           subtitle:
//           '${controller.statistics['pendingTherapists'] ?? 0} pending',
//         ),
//         _buildStatCard(
//           'Total Sessions',
//           controller.statistics['totalSessions']?.toString() ?? '0',
//           Icons.calendar_today,
//           Colors.purple,
//           subtitle: '${controller.statistics['pendingSessions'] ?? 0} pending',
//         ),
//         _buildStatCard(
//           'Completed',
//           controller.statistics['completedSessions']?.toString() ?? '0',
//           Icons.check_circle,
//           Colors.indigo,
//         ),
//       ],
//     );
//   }
//
//   Widget _buildStatCard(
//       String title,
//       String value,
//       IconData icon,
//       Color color, {
//         String? subtitle,
//       }) {
//     return Card(
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(icon, color: color, size: 24),
//                 ),
//               ],
//             ),
//             const Spacer(),
//             Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 32,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             const SizedBox(height: 4),
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: Colors.grey.shade600,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             if (subtitle != null) ...[
//               const SizedBox(height: 4),
//               Text(
//                 subtitle,
//                 style: TextStyle(
//                   fontSize: 12,
//                   color: Colors.grey.shade500,
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildQuickActions(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Quick Actions',
//           style: Theme.of(context).textTheme.titleLarge?.copyWith(
//             fontWeight: FontWeight.bold,
//           ),
//         ),
//         const SizedBox(height: 12),
//         GridView.count(
//           crossAxisCount: 3,
//           crossAxisSpacing: 12,
//           mainAxisSpacing: 12,
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           childAspectRatio: 1,
//           children: [
//             _buildActionCard(
//               'Clients',
//               Icons.people,
//               Colors.blue,
//               controller.navigateToClients,
//             ),
//             _buildActionCard(
//               'Therapists',
//               Icons.medical_services,
//               Colors.green,
//               controller.navigateToTherapists,
//             ),
//             _buildActionCard(
//               'Sessions',
//               Icons.calendar_today,
//               Colors.purple,
//               controller.navigateToSessions,
//             ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   Widget _buildActionCard(
//       String title,
//       IconData icon,
//       Color color,
//       VoidCallback onTap,
//       ) {
//     return Card(
//       elevation: 2,
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Icon(icon, color: color, size: 32),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildPendingApprovals() {
//     final firebaseService = Get.find<FirebaseAdminService>();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               'Pending Therapist Approvals',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//             Obx(() {
//               final pendingCount =
//                   controller.statistics['pendingTherapists'] ?? 0;
//               if (pendingCount > 0) {
//                 return Container(
//                   padding:
//                   const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                   decoration: BoxDecoration(
//                     color: Colors.orange.shade100,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Text(
//                     '$pendingCount',
//                     style: TextStyle(
//                       color: Colors.orange.shade800,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 12,
//                     ),
//                   ),
//                 );
//               }
//               return const SizedBox.shrink();
//             }),
//           ],
//         ),
//         const SizedBox(height: 12),
//         StreamBuilder<QuerySnapshot>(
//           stream: firebaseService.getPendingTherapistsStream(),
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(
//                 child: Padding(
//                   padding: EdgeInsets.all(20.0),
//                   child: CircularProgressIndicator(),
//                 ),
//               );
//             }
//
//             if (snapshot.hasError) {
//               return Center(
//                 child: Text('Error: ${snapshot.error}'),
//               );
//             }
//
//             if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//               return Card(
//                 child: Padding(
//                   padding: const EdgeInsets.all(20.0),
//                   child: Center(
//                     child: Column(
//                       children: [
//                         Icon(
//                           Icons.check_circle_outline,
//                           size: 48,
//                           color: Colors.grey.shade400,
//                         ),
//                         const SizedBox(height: 8),
//                         Text(
//                           'No pending approvals',
//                           style: TextStyle(
//                             color: Colors.grey.shade600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               );
//             }
//
//             return ListView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: snapshot.data!.docs.length,
//               itemBuilder: (context, index) {
//                 final doc = snapshot.data!.docs[index];
//                 final data = doc.data() as Map<String, dynamic>;
//
//                 return Card(
//                   margin: const EdgeInsets.only(bottom: 8),
//                   child: ListTile(
//                     leading: CircleAvatar(
//                       backgroundColor: Colors.orange.shade100,
//                       child: Icon(
//                         Icons.person,
//                         color: Colors.orange.shade700,
//                       ),
//                     ),
//                     title: Text(
//                       '${data['firstName']} ${data['lastName']}',
//                       style: const TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                     subtitle: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(data['email'] ?? ''),
//                         Text(
//                           'Specialization: ${data['specialization'] ?? 'N/A'}',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       ],
//                     ),
//                     trailing: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.check_circle,
//                               color: Colors.green),
//                           onPressed: () =>
//                               _approveTherapist(context, doc.id, data),
//                           tooltip: 'Approve',
//                         ),
//                         IconButton(
//                           icon:
//                           const Icon(Icons.cancel, color: Colors.red),
//                           onPressed: () =>
//                               _rejectTherapist(context, doc.id, data),
//                           tooltip: 'Reject',
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             );
//           },
//         ),
//       ],
//     );
//   }
//
//   void _approveTherapist(
//       BuildContext context, String therapistId, Map<String, dynamic> data) {
//     Get.dialog(
//       AlertDialog(
//         title: const Text('Approve Therapist'),
//         content: Text(
//             'Are you sure you want to approve ${data['firstName']} ${data['lastName']}?'),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Get.back();
//               try {
//                 final firebaseService = Get.find<FirebaseAdminService>();
//                 await firebaseService.approveTherapist(therapistId);
//                 showAppSnack(
//                   'Success',
//                   'Therapist approved successfully',
//                   snackPosition: SnackPosition.BOTTOM,
//                   backgroundColor: Colors.green,
//                   colorText: Colors.white,
//                 );
//                 controller.loadStatistics();
//               } catch (e) {
//                 showAppSnack(
//                   'Error',
//                   'Failed to approve therapist',
//                   snackPosition: SnackPosition.BOTTOM,
//                   backgroundColor: Colors.red,
//                   colorText: Colors.white,
//                 );
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.green,
//             ),
//             child: const Text('Approve'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _rejectTherapist(
//       BuildContext context, String therapistId, Map<String, dynamic> data) {
//     Get.dialog(
//       AlertDialog(
//         title: const Text('Reject Therapist'),
//         content: Text(
//             'Are you sure you want to reject ${data['firstName']} ${data['lastName']}?'),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Get.back();
//               try {
//                 final firebaseService = Get.find<FirebaseAdminService>();
//                 await firebaseService.rejectTherapist(therapistId);
//                 showAppSnack(
//                   'Success',
//                   'Therapist rejected',
//                   snackPosition: SnackPosition.BOTTOM,
//                   backgroundColor: Colors.orange,
//                   colorText: Colors.white,
//                 );
//                 controller.loadStatistics();
//               } catch (e) {
//                 showAppSnack(
//                   'Error',
//                   'Failed to reject therapist',
//                   snackPosition: SnackPosition.BOTTOM,
//                   backgroundColor: Colors.red,
//                   colorText: Colors.white,
//                 );
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//             ),
//             child: const Text('Reject'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _showLogoutDialog(BuildContext context) {
//     Get.dialog(
//       AlertDialog(
//         title: const Text('Logout'),
//         content: const Text('Are you sure you want to logout?'),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: const Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Get.back();
//               controller.logout();
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.red,
//             ),
//             child: const Text('Logout'),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/firebase_service.dart';
import '../../utils/custom_widgets.dart';
import '../controllers/admin_controller.dart';
import 'package:jp_wellness/core/utils/app_snack.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final DashboardController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(DashboardController());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // appBar: AppBar(
      //   title: Column(
      //     crossAxisAlignment: CrossAxisAlignment.start,
      //     children: [
      //       const Text(
      //         'Admin Dashboard',
      //         style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      //       ),
      //       Obx(() => Text(
      //         controller.adminEmail,
      //         style: const TextStyle(fontSize: 11),
      //         overflow: TextOverflow.ellipsis,
      //       )),
      //     ],
      //   ),
      //   actions: [
      //     IconButton(
      //       icon: const Icon(Icons.refresh),
      //       onPressed: controller.loadStatistics,
      //       tooltip: 'Refresh',
      //     ),
      //     IconButton(
      //       icon: const Icon(Icons.logout),
      //       onPressed: () => _showLogoutDialog(context),
      //       tooltip: 'Logout',
      //     ),
      //   ],
      // ),
      body: RefreshIndicator(
        onRefresh: controller.loadStatistics,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${getGreeting()}, Juanita',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    // mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: controller.loadStatistics,
                        tooltip: 'Refresh',
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: () => _showLogoutDialog(context),
                        tooltip: 'Logout',
                      ),
                    ],
                  )
                ],
              ),
              const SizedBox(height: 20),

              Obx(() => _buildStatisticsGrid()),
              const SizedBox(height: 24),
              _buildQuickActions(context),
              const SizedBox(height: 24),
              _buildPendingApprovals(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      children: [
        _buildStatCard(
          'Total Clients',
          controller.statistics['totalClients']?.toString() ?? '0',
          Icons.people,
          Colors.blue,
        ),
        _buildStatCard(
          'Total Therapists',
          controller.statistics['totalTherapists']?.toString() ?? '0',
          Icons.medical_services,
          Colors.green,
          subtitle: '${controller.statistics['pendingTherapists'] ?? 0} pending',
        ),
        _buildStatCard(
          'Total Sessions',
          controller.statistics['totalSessions']?.toString() ?? '0',
          Icons.calendar_today,
          Colors.purple,
          subtitle: '${controller.statistics['pendingSessions'] ?? 0} pending',
        ),
        _buildStatCard(
          'Completed',
          controller.statistics['completedSessions']?.toString() ?? '0',
          Icons.check_circle,
          Colors.indigo,
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color, {
        String? subtitle,
      }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null)
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1,
          children: [
            _buildActionCard(
              'Clients',
              Icons.people,
              Colors.blue,
              controller.navigateToClients,
            ),
            _buildActionCard(
              'Therapists',
              Icons.medical_services,
              Colors.green,
              controller.navigateToTherapists,
            ),
            _buildActionCard(
              'Sessions',
              Icons.calendar_today,
              Colors.purple,
              controller.navigateToSessions,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
      String title,
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPendingApprovals() {
    final firebaseService = Get.find<FirebaseAdminService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Flexible(
              child: Text(
                'Pending Therapist Approvals',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Obx(() {
              final pendingCount = controller.statistics['pendingTherapists'] ?? 0;
              if (pendingCount > 0) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$pendingCount',
                    style: TextStyle(
                      color: Colors.orange.shade800,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: firebaseService.getPendingTherapistsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text('Error: ${snapshot.error}'),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 48,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'No pending approvals',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final doc = snapshot.data!.docs[index];
                final data = doc.data() as Map<String, dynamic>;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade100,
                      child: Icon(
                        Icons.person,
                        color: Colors.orange.shade700,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      data['name'] ?? '',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['email'] ?? '',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          'Specialization: ${((data['massageTypes'] as List?) ?? const []).join(', ')}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.check_circle, color: Colors.green, size: 20),
                          onPressed: () => _approveTherapist(context, doc.id, data),
                          tooltip: 'Approve',
                        ),
                        IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.red, size: 20),
                          onPressed: () => _rejectTherapist(context, doc.id, data),
                          tooltip: 'Reject',
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  void _approveTherapist(BuildContext context, String therapistId, Map<String, dynamic> data) {
    Get.dialog(
      AlertDialog(
        title: const Text('Approve Therapist'),
        content: Text('Are you sure you want to approve ${data['name'] ?? 'this therapist'}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              try {
                final firebaseService = Get.find<FirebaseAdminService>();
                await firebaseService.approveTherapist(therapistId);
                showAppSnack(
                  'Success',
                  'Therapist approved successfully',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.green,
                  colorText: Colors.white,
                );
                controller.loadStatistics();
              } catch (e) {
                showAppSnack(
                  'Error',
                  'Failed to approve therapist',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _rejectTherapist(BuildContext context, String therapistId, Map<String, dynamic> data) {
    Get.dialog(
      AlertDialog(
        title: const Text('Reject Therapist'),
        content: Text('Are you sure you want to reject ${data['name'] ?? 'this therapist'}?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              try {
                final firebaseService = Get.find<FirebaseAdminService>();
                await firebaseService.rejectTherapist(therapistId);
                showAppSnack(
                  'Success',
                  'Therapist rejected',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.orange,
                  colorText: Colors.white,
                );
                controller.loadStatistics();
              } catch (e) {
                showAppSnack(
                  'Error',
                  'Failed to reject therapist',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.logout();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}