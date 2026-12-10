//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../../../core/models/data_models.dart';
// import '../../../core/utils/custom_widgets.dart';
// import '../../../data/controllers/therapist_session_controller.dart';
// import '../../widgets/bottom_nav_bar.dart';
//
// class TherapistDashboardScreen extends StatelessWidget {
//   const TherapistDashboardScreen({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.put(TherapistSessionsController());
//
//     return PopScope(
//       canPop: false,
//       onPopInvoked: (val){
//         showExitDialog();
//       },
//       child: Scaffold(
//         backgroundColor: Colors.grey.shade50,
//         appBar: AppBar(
//           backgroundColor: Colors.white,
//           elevation: 1,
//           title: const Text(
//             'Upcoming Sessions',
//             style: TextStyle(
//               color: Colors.black,
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           centerTitle: true,
//         ),
//         body: Column(
//           children: [
//             // Filter Chips
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               child: Obx(() => SingleChildScrollView(
//                 scrollDirection: Axis.horizontal,
//                 child: Row(
//                   children: controller.filterOptions.map((filter) {
//                     final isSelected = controller.selectedFilter.value == filter;
//                     return Padding(
//                       padding: const EdgeInsets.only(right: 8),
//                       child: FilterChip(
//                         label: Text(filter),
//                         selected: isSelected,
//                         onSelected: (_) => controller.setFilter(filter),
//                         backgroundColor: Colors.grey.shade100,
//                         selectedColor: Colors.blue.shade50,
//                         labelStyle: TextStyle(
//                           color: isSelected ? Colors.blue : Colors.grey.shade700,
//                           fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//                         ),
//                         side: BorderSide(
//                           color: isSelected ? Colors.blue : Colors.grey.shade300,
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ),
//               )),
//             ),
//             // Sessions List
//             Expanded(
//               child: Obx(() {
//                 if (controller.isLoading.value) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//
//                 final filteredSessions = controller.filteredSessions;
//
//                 if (filteredSessions.isEmpty) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.event_busy,
//                           size: 64,
//                           color: Colors.grey.shade400,
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           'No sessions found',
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.grey.shade600,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 }
//
//                 // Group sessions by date
//                 final groupedSessions = <String, List<SessionModel>>{};
//                 for (var session in filteredSessions) {
//                   final dateKey = session.formattedDate;
//                   if (!groupedSessions.containsKey(dateKey)) {
//                     groupedSessions[dateKey] = [];
//                   }
//                   groupedSessions[dateKey]!.add(session);
//                 }
//
//                 return RefreshIndicator(
//                   onRefresh: controller.refreshSessions,
//                   child: ListView.builder(
//                     padding: const EdgeInsets.all(16),
//                     itemCount: groupedSessions.length,
//                     itemBuilder: (context, index) {
//                       final dateKey = groupedSessions.keys.elementAt(index);
//                       final sessionsForDate = groupedSessions[dateKey]!;
//
//                       return Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // Date Header
//                           Padding(
//                             padding: const EdgeInsets.only(bottom: 12, left: 4),
//                             child: Text(
//                               dateKey,
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                                 color: Colors.grey.shade800,
//                               ),
//                             ),
//                           ),
//                           // Sessions for this date
//                           ...sessionsForDate.map((session) => Padding(
//                             padding: const EdgeInsets.only(bottom: 12),
//                             child: _SessionCard(session: session),
//                           )),
//                           const SizedBox(height: 8),
//                         ],
//                       );
//                     },
//                   ),
//                 );
//               }),
//             ),
//           ],
//         ),
//         bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 0),
//       ),
//     );
//   }
// }
//
// class _SessionCard extends StatelessWidget {
//   final SessionModel session;
//
//   const _SessionCard({required this.session});
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<TherapistSessionsController>();
//
//     return GestureDetector(
//       onTap: () => controller.viewSessionDetails(session),
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         padding: const EdgeInsets.all(16),
//         child: Row(
//           children: [
//             // Client Avatar
//             CircleAvatar(
//               radius: 28,
//               backgroundImage: NetworkImage(session.clientImage),
//             ),
//             const SizedBox(width: 12),
//             // Session Info
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     session.clientName,
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     '${session.sessionType} - ${session.duration} min',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                   const SizedBox(height: 2),
//                   Text(
//                     session.timeSlot,
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.grey.shade600,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             // Location Badge
//             Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: session.location == 'Hotel'
//                     ? Colors.blue.shade50
//                     : Colors.green.shade50,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 session.location,
//                 style: TextStyle(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: session.location == 'Hotel'
//                       ? Colors.blue.shade700
//                       : Colors.green.shade700,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 8),
//             Icon(
//               Icons.chevron_right,
//               color: Colors.grey.shade400,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class SessionDetailScreen extends StatelessWidget {
//   final SessionModel session;
//
//   const SessionDetailScreen({Key? key, required this.session}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = Get.find<TherapistSessionsController>();
//
//     return Scaffold(
//       backgroundColor: Colors.grey.shade50,
//       appBar: AppBar(
//         backgroundColor: Colors.white,
//         elevation: 1,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.black),
//           onPressed: () => Get.back(),
//         ),
//         title: const Text(
//           'Session Details',
//           style: TextStyle(
//             color: Colors.black,
//             fontSize: 20,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             // Client Info Section
//             Container(
//               color: Colors.white,
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 children: [
//                   CircleAvatar(
//                     radius: 40,
//                     backgroundImage: NetworkImage(session.clientImage),
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     session.clientName,
//                     style: const TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.black87,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                     decoration: BoxDecoration(
//                       color: Colors.green.shade50,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Text(
//                       'Confirmed',
//                       style: TextStyle(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.green.shade700,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 12),
//             // Session Details Card
//             Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 children: [
//                   _buildDetailRow(
//                     icon: Icons.spa,
//                     label: 'Session Type',
//                     value: session.sessionType,
//                   ),
//                   const Divider(height: 1),
//                   _buildDetailRow(
//                     icon: Icons.access_time,
//                     label: 'Date & Time',
//                     value: '${session.formattedDate} at ${session.formattedTime}',
//                   ),
//                   const Divider(height: 1),
//                   _buildDetailRow(
//                     icon: Icons.timer,
//                     label: 'Duration',
//                     value: '${session.duration} minutes',
//                   ),
//                   const Divider(height: 1),
//                   _buildDetailRow(
//                     icon: Icons.location_on,
//                     label: 'Location',
//                     value: session.location,
//                   ),
//                   const Divider(height: 1),
//                   _buildDetailRow(
//                     icon: Icons.attach_money,
//                     label: 'Amount',
//                     value: '\$${session.amount.toStringAsFixed(0)}',
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Address Card (if location is specified)
//             Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               padding: const EdgeInsets.all(16),
//               child: Row(
//                 children: [
//                   Icon(Icons.map, color: Colors.blue.shade700),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           session.location == 'Hotel'
//                               ? 'Grand Hotel, Downtown'
//                               : 'Client\'s Home',
//                           style: const TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w600,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           session.location == 'Hotel'
//                               ? '123 Main Street, Suite 456'
//                               : '789 Oak Avenue, Apt 12',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   Icon(Icons.chevron_right, color: Colors.grey.shade400),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 16),
//             // Notes Card
//             Container(
//               margin: const EdgeInsets.symmetric(horizontal: 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Icon(Icons.note, color: Colors.orange.shade700),
//                       const SizedBox(width: 8),
//                       const Text(
//                         'Session Notes',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.black87,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     'Client prefers light to medium pressure. Focus on lower back and shoulders.',
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey.shade700,
//                       height: 1.5,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 24),
//             // Action Buttons
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: OutlinedButton(
//                       onPressed: () {
//                         controller.cancelSession(session.id);
//                       },
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         side: BorderSide(color: Colors.red.shade400),
//                       ),
//                       child: Text(
//                         'Cancel Session',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                           color: Colors.red.shade700,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         // Reschedule functionality
//                         Get.snackbar(
//                           'Info',
//                           'Reschedule feature coming soon',
//                           snackPosition: SnackPosition.BOTTOM,
//                         );
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.grey.shade900,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: const Text(
//                         'Reschedule',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 24),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow({
//     required IconData icon,
//     required String label,
//     required String value,
//   }) {
//     return Padding(
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         children: [
//           Icon(icon, size: 20, color: Colors.grey.shade600),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey.shade600,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 15,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import '../../../core/models/data_models.dart';
import '../../../core/utils/custom_widgets.dart';
import '../../../data/controllers/therapist_session_controller.dart';
import '../../../data/controllers/user_controller.dart';
import '../../widgets/bottom_nav_bar.dart';
import 'feedback_screen.dart';
import 'therapist_availability_screen.dart';
import '../../../core/services/notification_service.dart';

class TherapistDashboardScreen extends StatelessWidget {
  const TherapistDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(TherapistSessionsController());
    final userController = Get.find<UserController>();

    return PopScope(
      canPop: false,
      onPopInvoked: (val) {
        // showExitDialog();
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              // Header Section
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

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
                    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(userController.userUid.value)
                          .snapshots(),
                      builder: (context, snapshot) {
                        final data = snapshot.data?.data();
                        if (data == null || data['isApproved'] == true) {
                          return const SizedBox.shrink();
                        }
                        final rejected = data['isActive'] == false;
                        return Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: rejected ? Colors.red.shade50 : Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: rejected ? Colors.red.shade200 : Colors.amber.shade200,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                rejected ? Icons.block : Icons.hourglass_top,
                                color: rejected ? Colors.red.shade700 : Colors.amber.shade800,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  rejected
                                      ? 'Your application was not approved. Please contact support.'
                                      : 'Your profile is waiting for admin approval. Clients will be able to book you once it is approved.',
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    // Row(
                    //   children: [
                    //     const Text(
                    //       'Hi, Emma 👋',
                    //       style: TextStyle(
                    //         fontSize: 24,
                    //         fontWeight: FontWeight.bold,
                    //         color: Colors.black,
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    const SizedBox(height: 20),
                    // Stats Row
                    Obx(() {
                      final todaySessions = controller.sessions
                          .where((s) => s.formattedDate == 'Today')
                          .length;
                      // final todayEarnings = controller.sessions
                      //     .where((s) => s.formattedDate == 'Today' && s.status == 'confirmed')
                      //     .fold(0.0, (sum, s) => sum + s.amount);

                      return Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Today\'s\nSessions',
                              '$todaySessions',
                              Colors.white,
                            ),
                          ),
                          // const SizedBox(width: 12),
                          // Expanded(
                          //   child: _buildStatCard(
                          //     'Earnings\nToday',
                          //     '\$${todayEarnings.toInt()}',
                          //     Colors.white,
                          //   ),
                          // ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Rating',
                              controller.averageRating == null
                                  ? 'No ratings'
                                  : '⭐ ${controller.averageRating!.toStringAsFixed(1)}',
                              Colors.white,
                            ),
                          ),
                        ],
                      );
                    }),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildShortcut(
                            Icons.schedule,
                            'Availability',
                            () => Get.to(() => const AvailabilityScreen()),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildShortcut(
                            Icons.rate_review_outlined,
                            'Client Feedback',
                            () => Get.to(() => const FeedbackListScreen()),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Upcoming Sessions Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Upcoming Sessions',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Sessions List
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Filter upcoming sessions only (today and future)
                  final upcomingSessions = controller.sessions.where((session) {
                    final now = DateTime.now();
                    final today = DateTime(now.year, now.month, now.day);
                    final sessionDay = DateTime(session.date.year, session.date.month, session.date.day);
                    return sessionDay.isAfter(today.subtract(const Duration(days: 1))) &&
                        (session.status == 'pending' || session.status == 'confirmed');
                  }).toList();

                  if (upcomingSessions.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No upcoming sessions',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: controller.refreshSessions,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: upcomingSessions.length,
                      itemBuilder: (context, index) {
                        final session = upcomingSessions[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _SessionCard(session: session),
                        );
                      },
                    ),
                  );
                }),
              ),

              // View Payout History Button
              // Padding(
              //   padding: const EdgeInsets.all(20),
              //   child: SizedBox(
              //     width: double.infinity,
              //     child: ElevatedButton(
              //       onPressed: () {
              //         Get.snackbar(
              //           'Coming Soon',
              //           'Payout history feature coming soon',
              //           snackPosition: SnackPosition.BOTTOM,
              //         );
              //       },
              //       style: ElevatedButton.styleFrom(
              //         backgroundColor: const Color(0xFF1A3A52),
              //         padding: const EdgeInsets.symmetric(vertical: 16),
              //         shape: RoundedRectangleBorder(
              //           borderRadius: BorderRadius.circular(12),
              //         ),
              //         elevation: 0,
              //       ),
              //       child: const Text(
              //         'View Payout History',
              //         style: TextStyle(
              //           fontSize: 16,
              //           fontWeight: FontWeight.w600,
              //           color: Colors.white,
              //         ),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 0),
      ),
    );
  }

  Widget _buildShortcut(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF1A3A52)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final SessionModel session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TherapistSessionsController>();

    return GestureDetector(
      onTap: () => controller.viewSessionDetails(session),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Session Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.clientName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.sessionType} - ${session.duration} min',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${session.formattedDate} • ${session.formattedTime}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            // Location Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: session.location.toLowerCase().contains('hotel')
                    ? Colors.blue.shade50
                    : Colors.green.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                session.location,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: session.location.toLowerCase().contains('hotel')
                      ? Colors.blue.shade700
                      : Colors.green.shade700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.chevron_right,
              color: Colors.grey.shade400,
            ),
          ],
        ),
      ),
    );
  }
}

class SessionDetailScreen extends StatelessWidget {
  final SessionModel session;

  const SessionDetailScreen({Key? key, required this.session}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<TherapistSessionsController>();
    final isPending = session.status.toLowerCase() == 'pending';

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    children: [

                      const SizedBox(height: 30),

                      // Logo
                      webImageWidget('assets/icons/app_icon.png', height: 90, width: 90),

                      const SizedBox(height: 20),

                      // Title
                      Text(
                        isPending ? 'New Session Request' : 'Session Details',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Client Name
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              session.clientName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 25),

                            // Details Grid
                            _buildDetailGrid('Massage Type', session.sessionType),
                            const SizedBox(height: 16),
                            _buildDetailGrid('Duration', '${session.duration} min'),
                            const SizedBox(height: 16),
                            _buildDetailGrid(
                              'Date and Time',
                              '${session.formattedDate} – ${session.formattedTime}',
                            ),
                            const SizedBox(height: 16),
                            _buildDetailGrid('Location Type', session.location),
                            const SizedBox(height: 16),
                            _buildDetailGrid('Address', session.locationAddress),
                            const SizedBox(height: 16),
                            _buildDetailGrid('Price', '\$${session.amount.toInt()}'),

                            if (session.notes.isNotEmpty) ...[
                              const SizedBox(height: 30),

                              // Notes Section
                              const Text(
                                'Notes',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                session.notes,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Optional',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Action Buttons
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 30),
                        child: Column(
                          children: [
                            if (isPending) ...[
                              // Accept and Decline for pending sessions
                              ElevatedButton(
                                onPressed: () {
                                  controller.acceptSession(session.id);
                                },
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 50),
                                  backgroundColor: const Color(0xFF1A3A52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Accept Session',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: () {
                                  controller.declineSession(session.id);
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 50),
                                  side: BorderSide(color: Colors.grey[300]!),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Decline',
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ] else if (session.status == 'confirmed') ...[
                              if (session.date.isBefore(DateTime.now())) ...[
                                ElevatedButton(
                                  onPressed: () => controller.markCompleted(session.id),
                                  style: ElevatedButton.styleFrom(
                                    minimumSize: const Size(double.infinity, 50),
                                    backgroundColor: Colors.blue.shade700,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text(
                                    'Mark as Completed',
                                    style: TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                                ),
                                const SizedBox(height: 12),
                              ],
                              // Cancel and Reschedule for confirmed sessions
                              OutlinedButton(
                                onPressed: () {
                                  controller.cancelSession(session.id);
                                },
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 50),
                                  side: BorderSide(color: Colors.red.shade300),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  'Cancel Session',
                                  style: TextStyle(
                                    color: Colors.red.shade700,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () =>
                                    controller.rescheduleSession(context, session),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 50),
                                  backgroundColor: const Color(0xFF1A3A52),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Reschedule',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),

            // Close Button at bottom
            Container(
              padding: const EdgeInsets.all(16),
              child: TextButton(
                onPressed: () => Get.back(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.arrow_back, size: 20, color: Colors.grey[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Back',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailGrid(String label, String value) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}

/// Therapist "Bookings" tab: every booking, filterable by status, including
/// past confirmed sessions that still need to be marked as completed.
class TherapistBookingsScreen extends StatelessWidget {
  const TherapistBookingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<TherapistSessionsController>()
        ? Get.find<TherapistSessionsController>()
        : Get.put(TherapistSessionsController());

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 20, 20, 12),
                child: Text(
                  'My Bookings',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(
                height: 40,
                child: Obx(() => ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: controller.filterOptions.map((filter) {
                        final selected = controller.selectedFilter.value == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(filter),
                            selected: selected,
                            onSelected: (_) => controller.setFilter(filter),
                            selectedColor: const Color(0xFF1A3A52),
                            labelStyle: TextStyle(
                              color: selected ? Colors.white : Colors.black,
                            ),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    )),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final list = controller.filteredSessions.toList()
                    ..sort((a, b) => b.date.compareTo(a.date));
                  if (list.isEmpty) {
                    return Center(
                      child: Text(
                        'No bookings',
                        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                      ),
                    );
                  }
                  return RefreshIndicator(
                    onRefresh: controller.refreshSessions,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: list.length,
                      itemBuilder: (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _SessionCard(session: list[index]),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
        bottomNavigationBar: BottomNavBar(context: context, selectedIndex: 1),
      ),
    );
  }
}
