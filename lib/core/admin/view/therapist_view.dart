// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
// import 'package:jp_wellness/core/admin/controllers/therapists_controller.dart';
//
// import '../../services/firebase_service.dart';
//
// class TherapistsView extends StatefulWidget {
//   const TherapistsView({super.key});
//
//   @override
//   State<TherapistsView> createState() => _TherapistsViewState();
// }
//
// class _TherapistsViewState extends State<TherapistsView> {
//   final controller = Get.put(TherapistsController());
//
//   @override
//   Widget build(BuildContext context) {
//     final firebaseService = Get.find<FirebaseAdminService>();
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Therapists Management'),
//       ),
//       body: Column(
//         children: [
//           // Search and Filter Bar
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.grey.shade50,
//             child: Column(
//               children: [
//                 TextField(
//                   controller: controller.searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Search by name, email or specialization...',
//                     prefixIcon: const Icon(Icons.search),
//                     suffixIcon: Obx(() =>
//                     controller.searchQuery.value.isNotEmpty
//                         ? IconButton(
//                       icon: const Icon(Icons.clear),
//                       onPressed: () {
//                         controller.searchController.clear();
//                         controller.updateSearchQuery('');
//                       },
//                     )
//                         : const SizedBox.shrink()),
//                     filled: true,
//                     fillColor: Colors.white,
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   onChanged: controller.updateSearchQuery,
//                 ),
//                 const SizedBox(height: 12),
//                 SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                   child: Obx(() => SegmentedButton<String>(
//                     segments: const [
//                       ButtonSegment(value: 'all', label: Text('All')),
//                       ButtonSegment(value: 'pending', label: Text('Pending')),
//                       ButtonSegment(value: 'approved', label: Text('Approved')),
//                       ButtonSegment(value: 'rejected', label: Text('Rejected')),
//                     ],
//                     selected: {controller.selectedStatus.value},
//                     onSelectionChanged: (Set<String> newSelection) {
//                       controller.updateStatusFilter(newSelection.first);
//                     },
//                   )),
//                 ),
//               ],
//             ),
//           ),
//
//           // Therapists List
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: firebaseService.getTherapistsStream(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//
//                 if (snapshot.hasError) {
//                   return Center(child: Text('Error: ${snapshot.error}'));
//                 }
//
//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return const Center(child: Text('No therapists found'));
//                 }
//
//                 final filteredDocs = snapshot.data!.docs.where((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   return controller.matchesFilter(data);
//                 }).toList();
//
//                 if (filteredDocs.isEmpty) {
//                   return const Center(child: Text('No therapists match your search'));
//                 }
//
//                 return ListView.builder(
//                   padding: const EdgeInsets.all(16),
//                   itemCount: filteredDocs.length,
//                   itemBuilder: (context, index) {
//                     final doc = filteredDocs[index];
//                     final data = doc.data() as Map<String, dynamic>;
//                     return _buildTherapistCard(doc.id, data);
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildTherapistCard(String therapistId, Map<String, dynamic> data) {
//     final firstName = data['firstName'] ?? '';
//     final lastName = data['lastName'] ?? '';
//     final email = data['email'] ?? '';
//     final specialization = data['specialization'] ?? 'N/A';
//     final licenseNumber = data['licenseNumber'] ?? 'N/A';
//     final status = data['status'] ?? 'pending';
//
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: ExpansionTile(
//         leading: CircleAvatar(
//           backgroundColor: _getStatusColor(status).withOpacity(0.1),
//           child: Icon(Icons.medical_services, color: _getStatusColor(status)),
//         ),
//         title: Text('$firstName $lastName', style: const TextStyle(fontWeight: FontWeight.bold)),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 4),
//             Text(email),
//             const SizedBox(height: 4),
//             Text('Specialization: $specialization', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
//             const SizedBox(height: 4),
//             _buildStatusBadge(status),
//           ],
//         ),
//         children: [
//           const Divider(),
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 _buildInfoRow(Icons.badge, 'License Number', licenseNumber),
//                 const SizedBox(height: 16),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     if (status == 'pending') ...[
//                       ElevatedButton.icon(
//                         onPressed: () => controller.approveTherapist(therapistId, '$firstName $lastName'),
//                         icon: const Icon(Icons.check_circle, size: 18),
//                         label: const Text('Approve'),
//                         style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
//                       ),
//                       const SizedBox(width: 8),
//                       OutlinedButton.icon(
//                         onPressed: () => controller.rejectTherapist(therapistId, '$firstName $lastName'),
//                         icon: const Icon(Icons.cancel, size: 18),
//                         label: const Text('Reject'),
//                         style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
//                       ),
//                       const SizedBox(width: 8),
//                     ],
//                     IconButton(
//                       onPressed: () => controller.deleteTherapist(therapistId, '$firstName $lastName'),
//                       icon: const Icon(Icons.delete),
//                       color: Colors.red,
//                       tooltip: 'Delete',
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Row(
//       children: [
//         Icon(icon, size: 18, color: Colors.grey.shade600),
//         const SizedBox(width: 8),
//         Text('$label: ', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
//         Expanded(child: Text(value, style: TextStyle(color: Colors.grey.shade600))),
//       ],
//     );
//   }
//
//   Widget _buildStatusBadge(String status) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: _getStatusColor(status).withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Text(status.toUpperCase(), style: TextStyle(color: _getStatusColor(status), fontSize: 11, fontWeight: FontWeight.bold)),
//     );
//   }
//
//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'approved': return Colors.green;
//       case 'pending': return Colors.orange;
//       case 'rejected': return Colors.red;
//       default: return Colors.grey;
//     }
//   }
// }

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../services/firebase_service.dart';
import '../controllers/therapists_controller.dart';

class TherapistsView extends StatefulWidget {
  const TherapistsView({super.key});

  @override
  State<TherapistsView> createState() => _TherapistsViewState();
}

class _TherapistsViewState extends State<TherapistsView> {
  late final TherapistsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(TherapistsController());
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = Get.find<FirebaseAdminService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Therapists Management')),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Column(
              children: [
                TextField(
                  controller: controller.searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name, email or specialization...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: Obx(() => controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        controller.searchController.clear();
                        controller.updateSearchQuery('');
                      },
                    )
                        : const SizedBox.shrink()),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: controller.updateSearchQuery,
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Obx(() => SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'all', label: Text('All')),
                      ButtonSegment(value: 'pending', label: Text('Pending')),
                      ButtonSegment(value: 'approved', label: Text('Approved')),
                      ButtonSegment(value: 'rejected', label: Text('Rejected')),
                    ],
                    selected: {controller.selectedStatus.value},
                    onSelectionChanged: (Set<String> newSelection) {
                      controller.updateStatusFilter(newSelection.first);
                    },
                  )),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firebaseService.getTherapistsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No therapists found'));
                }

                final filteredDocs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return controller.matchesFilter(data);
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(child: Text('No therapists match your search'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final doc = filteredDocs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildTherapistCard(doc.id, data);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildTherapistCard(String therapistId, Map<String, dynamic> data) {
  //   final firstName = data['firstName'] ?? '';
  //   final lastName = data['lastName'] ?? '';
  //   final email = data['email'] ?? '';
  //   final specialization = data['specialization'] ?? 'N/A';
  //   final licenseNumber = data['licenseNumber'] ?? 'N/A';
  //   final status = data['status'] ?? 'pending';
  //
  //   return Card(
  //     margin: const EdgeInsets.only(bottom: 12),
  //     child: ExpansionTile(
  //       tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //       childrenPadding: EdgeInsets.zero,
  //       leading: CircleAvatar(
  //         backgroundColor: _getStatusColor(status).withOpacity(0.1),
  //         child: Icon(Icons.medical_services, color: _getStatusColor(status), size: 20),
  //       ),
  //       title: Text(
  //         '$firstName $lastName',
  //         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
  //         overflow: TextOverflow.ellipsis,
  //       ),
  //       subtitle: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           const SizedBox(height: 4),
  //           Text(email, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
  //           const SizedBox(height: 4),
  //           Text(
  //             'Specialization: $specialization',
  //             style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
  //             overflow: TextOverflow.ellipsis,
  //           ),
  //           const SizedBox(height: 4),
  //           _buildStatusBadge(status),
  //         ],
  //       ),
  //       children: [
  //         const Divider(height: 1),
  //         Padding(
  //           padding: const EdgeInsets.all(16),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               _buildInfoRow(Icons.badge, 'License Number', licenseNumber),
  //               const SizedBox(height: 16),
  //               Wrap(
  //                 spacing: 8,
  //                 runSpacing: 8,
  //                 children: [
  //                   if (status == 'pending') ...[
  //                     ElevatedButton.icon(
  //                       onPressed: () => controller.approveTherapist(therapistId, '$firstName $lastName'),
  //                       icon: const Icon(Icons.check_circle, size: 16),
  //                       label: const Text('Approve', style: TextStyle(fontSize: 12)),
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: Colors.green,
  //                         foregroundColor: Colors.white,
  //                       ),
  //                     ),
  //                     OutlinedButton.icon(
  //                       onPressed: () => controller.rejectTherapist(therapistId, '$firstName $lastName'),
  //                       icon: const Icon(Icons.cancel, size: 16),
  //                       label: const Text('Reject', style: TextStyle(fontSize: 12)),
  //                       style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
  //                     ),
  //                   ],
  //                   IconButton(
  //                     onPressed: () => controller.deleteTherapist(therapistId, '$firstName $lastName'),
  //                     icon: const Icon(Icons.delete, size: 20),
  //                     color: Colors.red,
  //                     tooltip: 'Delete',
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildTherapistCard(String therapistId, Map<String, dynamic> data) {
    final name = data['name'] ?? '';
    final email = data['email'] ?? '';
    final bio = data['bio'] ?? 'N/A';
    final phone = data['phone'] ?? 'N/A';
    final isApproved = data['isApproved'] ?? false;
    final isActive = data['isActive'] ?? true;
    // Rejecting sets isApproved=false and isActive=false.
    final status = !isActive ? 'rejected' : (isApproved ? 'approved' : 'pending');
    final messageTypes = data['massageTypes'] as List<dynamic>? ?? [];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(status).withOpacity(0.1),
          child: Icon(Icons.medical_services, color: _getStatusColor(status), size: 20),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(email, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 4),
            Text(
              'Specialization: ${messageTypes.isNotEmpty ? messageTypes.join(", ") : "N/A"}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
            ),
            const SizedBox(height: 4),
            _buildStatusBadge(status),
          ],
        ),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow(Icons.phone, 'Phone', phone),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.info, 'Bio', bio),
                const SizedBox(height: 8),
                _buildInfoRow(Icons.star, 'Rating', data['rating']?.toString() ?? '0'),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showDocuments(therapistId, name),
                      icon: const Icon(Icons.badge_outlined, size: 16),
                      label: const Text('Documents', style: TextStyle(fontSize: 12)),
                    ),
                    if (status != 'approved') ...[
                      ElevatedButton.icon(
                        onPressed: () => controller.approveTherapist(therapistId, name),
                        icon: const Icon(Icons.check_circle, size: 16),
                        label: const Text('Approve', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      if (status == 'pending')
                        OutlinedButton.icon(
                          onPressed: () => controller.rejectTherapist(therapistId, name),
                          icon: const Icon(Icons.cancel, size: 16),
                          label: const Text('Reject', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                        ),
                    ],
                    IconButton(
                      onPressed: () => controller.deleteTherapist(therapistId, name),
                      icon: const Icon(Icons.delete, size: 20),
                      color: Colors.red,
                      tooltip: 'Delete',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Shows the license and insurance photos the therapist uploaded at sign-up.
  void _showDocuments(String therapistId, String name) {
    Get.dialog(
      AlertDialog(
        title: Text('$name — documents'),
        content: SizedBox(
          width: 420,
          child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            future: FirebaseFirestore.instance
                .collection('therapist_documents')
                .doc(therapistId)
                .get(),
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 120,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final data = snapshot.data?.data();
              Widget doc(String label, String key) {
                final encoded = data?[key] as String?;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    if (encoded == null || encoded.isEmpty)
                      Text('Not uploaded', style: TextStyle(color: Colors.grey.shade600))
                    else
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.memory(base64Decode(encoded), fit: BoxFit.contain),
                      ),
                    const SizedBox(height: 16),
                  ],
                );
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    doc('Massage license', 'license'),
                    doc('Insurance', 'insurance'),
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Text('$label: ', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey.shade700, fontSize: 13)),
        Expanded(child: Text(value, style: TextStyle(color: Colors.grey.shade600, fontSize: 13), overflow: TextOverflow.ellipsis)),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: _getStatusColor(status), fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
