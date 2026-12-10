//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:jp_wellness/core/admin/controllers/session_controller.dart';
//
// import '../../services/firebase_service.dart';
//
// class SessionsView extends StatefulWidget {
//   const SessionsView({super.key});
//
//   @override
//   State<SessionsView> createState() => _SessionsViewState();
// }
//
// class _SessionsViewState extends State<SessionsView> {
//   final controller = Get.put(SessionsController());
//
//   @override
//   Widget build(BuildContext context) {
//     final firebaseService = Get.find<FirebaseAdminService>();
//
//     return Scaffold(
//       appBar: AppBar(title: const Text('Sessions Management')),
//       body: Column(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.grey.shade50,
//             child: Column(
//               children: [
//                 TextField(
//                   controller: controller.searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Search by date or type...',
//                     prefixIcon: const Icon(Icons.search),
//                     filled: true,
//                     fillColor: Colors.white,
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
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
//                       ButtonSegment(value: 'confirmed', label: Text('Confirmed')),
//                       ButtonSegment(value: 'completed', label: Text('Completed')),
//                       ButtonSegment(value: 'cancelled', label: Text('Cancelled')),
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
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: firebaseService.getSessionsStream(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(child: CircularProgressIndicator());
//                 }
//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return const Center(child: Text('No sessions found'));
//                 }
//
//                 final filteredDocs = snapshot.data!.docs.where((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   return controller.matchesFilter(data);
//                 }).toList();
//
//                 return ListView.builder(
//                   padding: const EdgeInsets.all(16),
//                   itemCount: filteredDocs.length,
//                   itemBuilder: (context, index) {
//                     final doc = filteredDocs[index];
//                     final data = doc.data() as Map<String, dynamic>;
//                     return _buildSessionCard(doc.id, data, firebaseService);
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
//   Widget _buildSessionCard(String sessionId, Map<String, dynamic> data, FirebaseAdminService firebaseService) {
//     final date = data['date'] ?? 'N/A';
//     final time = data['time'] ?? 'N/A';
//     final type = data['sessionType'] ?? 'General';
//     final status = data['status'] ?? 'pending';
//     final clientId = data['clientId'];
//     final therapistId = data['therapistId'];
//
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: ExpansionTile(
//         leading: CircleAvatar(
//           backgroundColor: _getStatusColor(status).withOpacity(0.1),
//           child: Icon(Icons.calendar_today, color: _getStatusColor(status)),
//         ),
//         title: Text('$date at $time', style: const TextStyle(fontWeight: FontWeight.bold)),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Type: $type'),
//             _buildStatusBadge(status),
//           ],
//         ),
//         children: [
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 FutureBuilder<DocumentSnapshot>(
//                   future: firebaseService.getClient(clientId ?? ''),
//                   builder: (context, clientSnap) {
//                     if (clientSnap.hasData && clientSnap.data!.exists) {
//                       final clientData = clientSnap.data!.data() as Map<String, dynamic>;
//                       return Text('Client: ${clientData['firstName']} ${clientData['lastName']}');
//                     }
//                     return const Text('Client: Unknown');
//                   },
//                 ),
//                 FutureBuilder<DocumentSnapshot>(
//                   future: firebaseService.getTherapist(therapistId ?? ''),
//                   builder: (context, therapistSnap) {
//                     if (therapistSnap.hasData && therapistSnap.data!.exists) {
//                       final therapistData = therapistSnap.data!.data() as Map<String, dynamic>;
//                       return Text('Therapist: ${therapistData['firstName']} ${therapistData['lastName']}');
//                     }
//                     return const Text('Therapist: Unknown');
//                   },
//                 ),
//                 const SizedBox(height: 16),
//                 Wrap(
//                   spacing: 8,
//                   children: [
//                     if (status == 'pending') ...[
//                       ElevatedButton.icon(
//                         onPressed: () => controller.updateSessionStatus(sessionId, 'confirmed', '$date $time'),
//                         icon: const Icon(Icons.check, size: 18),
//                         label: const Text('Confirm'),
//                         style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
//                       ),
//                       OutlinedButton.icon(
//                         onPressed: () => controller.updateSessionStatus(sessionId, 'cancelled', '$date $time'),
//                         icon: const Icon(Icons.cancel, size: 18),
//                         label: const Text('Cancel'),
//                         style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
//                       ),
//                     ],
//                     if (status == 'confirmed')
//                       ElevatedButton.icon(
//                         onPressed: () => controller.updateSessionStatus(sessionId, 'completed', '$date $time'),
//                         icon: const Icon(Icons.check_circle, size: 18),
//                         label: const Text('Mark Complete'),
//                         style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
//                       ),
//                     IconButton(
//                       onPressed: () => controller.deleteSession(sessionId, '$date $time'),
//                       icon: const Icon(Icons.delete, color: Colors.red),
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
//       case 'confirmed': return Colors.blue;
//       case 'completed': return Colors.green;
//       case 'pending': return Colors.orange;
//       case 'cancelled': return Colors.red;
//       default: return Colors.grey;
//     }
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../services/firebase_service.dart';
import '../controllers/session_controller.dart';

class SessionsView extends StatefulWidget {
  const SessionsView({super.key});

  @override
  State<SessionsView> createState() => _SessionsViewState();
}

class _SessionsViewState extends State<SessionsView> {
  late final SessionsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(SessionsController());
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = Get.find<FirebaseAdminService>();

    return Scaffold(
      appBar: AppBar(title: const Text('Sessions Management')),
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
                    hintText: 'Search by date or type...',
                    prefixIcon: const Icon(Icons.search),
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
                      ButtonSegment(value: 'confirmed', label: Text('Confirmed')),
                      ButtonSegment(value: 'completed', label: Text('Completed')),
                      ButtonSegment(value: 'cancelled', label: Text('Cancelled')),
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
              stream: firebaseService.getSessionsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No sessions found'));
                }

                final filteredDocs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return controller.matchesFilter(data);
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(child: Text('No sessions match your search'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final doc = filteredDocs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildSessionCard(doc.id, data, firebaseService);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildSessionCard(String sessionId, Map<String, dynamic> data, FirebaseAdminService firebaseService) {
  //   final date = data['date'] ?? 'N/A';
  //   final time = data['time'] ?? 'N/A';
  //   final type = data['sessionType'] ?? 'General';
  //   final status = data['status'] ?? 'pending';
  //   final clientId = data['clientId'];
  //   final therapistId = data['therapistId'];
  //
  //   return Card(
  //     margin: const EdgeInsets.only(bottom: 12),
  //     child: ExpansionTile(
  //       tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //       childrenPadding: EdgeInsets.zero,
  //       leading: CircleAvatar(
  //         backgroundColor: _getStatusColor(status).withOpacity(0.1),
  //         child: Icon(Icons.calendar_today, color: _getStatusColor(status), size: 20),
  //       ),
  //       title: Text(
  //         '$date at $time',
  //         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
  //         overflow: TextOverflow.ellipsis,
  //       ),
  //       subtitle: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Text('Type: $type', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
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
  //               FutureBuilder<DocumentSnapshot>(
  //                 future: firebaseService.getClient(clientId ?? ''),
  //                 builder: (context, clientSnap) {
  //                   if (clientSnap.hasData && clientSnap.data!.exists) {
  //                     final clientData = clientSnap.data!.data() as Map<String, dynamic>;
  //                     return Text(
  //                       'Client: ${clientData['firstName']} ${clientData['lastName']}',
  //                       style: const TextStyle(fontSize: 13),
  //                       overflow: TextOverflow.ellipsis,
  //                     );
  //                   }
  //                   return const Text('Client: Unknown', style: TextStyle(fontSize: 13));
  //                 },
  //               ),
  //               const SizedBox(height: 4),
  //               FutureBuilder<DocumentSnapshot>(
  //                 future: firebaseService.getTherapist(therapistId ?? ''),
  //                 builder: (context, therapistSnap) {
  //                   if (therapistSnap.hasData && therapistSnap.data!.exists) {
  //                     final therapistData = therapistSnap.data!.data() as Map<String, dynamic>;
  //                     return Text(
  //                       'Therapist: ${therapistData['firstName']} ${therapistData['lastName']}',
  //                       style: const TextStyle(fontSize: 13),
  //                       overflow: TextOverflow.ellipsis,
  //                     );
  //                   }
  //                   return const Text('Therapist: Unknown', style: TextStyle(fontSize: 13));
  //                 },
  //               ),
  //               const SizedBox(height: 16),
  //               Wrap(
  //                 spacing: 8,
  //                 runSpacing: 8,
  //                 children: [
  //                   if (status == 'pending') ...[
  //                     ElevatedButton.icon(
  //                       onPressed: () => controller.updateSessionStatus(sessionId, 'confirmed', '$date $time'),
  //                       icon: const Icon(Icons.check, size: 16),
  //                       label: const Text('Confirm', style: TextStyle(fontSize: 12)),
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: Colors.green,
  //                         foregroundColor: Colors.white,
  //                       ),
  //                     ),
  //                     OutlinedButton.icon(
  //                       onPressed: () => controller.updateSessionStatus(sessionId, 'cancelled', '$date $time'),
  //                       icon: const Icon(Icons.cancel, size: 16),
  //                       label: const Text('Cancel', style: TextStyle(fontSize: 12)),
  //                       style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
  //                     ),
  //                   ],
  //                   if (status == 'confirmed')
  //                     ElevatedButton.icon(
  //                       onPressed: () => controller.updateSessionStatus(sessionId, 'completed', '$date $time'),
  //                       icon: const Icon(Icons.check_circle, size: 16),
  //                       label: const Text('Complete', style: TextStyle(fontSize: 12)),
  //                       style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
  //                     ),
  //                   IconButton(
  //                     onPressed: () => controller.deleteSession(sessionId, '$date $time'),
  //                     icon: const Icon(Icons.delete, color: Colors.red, size: 20),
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


  Widget _buildSessionCard(String sessionId, Map<String, dynamic> data, FirebaseAdminService firebaseService) {
    // Convert Timestamp to String
    final dateTimestamp = data['date'] as Timestamp?;
    final date = dateTimestamp != null
        ? DateFormat('MMM dd, yyyy').format(dateTimestamp.toDate())
        : 'N/A';

    final duration = data['duration']?.toString() ?? 'N/A';
    final type = data['massageType'] ?? 'General';
    final status = data['status'] ?? 'pending';
    final therapistName = data['therapistName'] ?? 'Unknown';
    final clientName = data['clientName'] ?? 'Unknown';
    final location = data['location'] ?? 'N/A';
    final price = data['price']?.toString() ?? 'N/A';
    final feedback = data['therapistFeedback'] as Map<String, dynamic>?;
    final reported = feedback?['violation'] == true;
    final rating = data['rating'];
    final review = (data['review'] ?? '').toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(status).withOpacity(0.1),
          child: Icon(Icons.calendar_today, color: _getStatusColor(status), size: 20),
        ),
        title: Text(
          date,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: $type', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
            Text('Duration: $duration mins', overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              children: [
                _buildStatusBadge(status),
                if (reported)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Reported',
                      style: TextStyle(fontSize: 11, color: Colors.red, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ],
        ),
        children: [
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Client: $clientName', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('Therapist: $therapistName', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('Location: $location', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('Price: \$$price', style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis),
                if (rating != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Client rating: $rating/5${review.isNotEmpty ? ' — "$review"' : ''}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
                if (feedback != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: reported ? Colors.red.withOpacity(0.06) : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${reported ? 'Therapist report' : 'Therapist note'} '
                      '(${feedback['rating'] ?? '-'}): ${feedback['note'] ?? ''}',
                      style: TextStyle(
                        fontSize: 13,
                        color: reported ? Colors.red.shade800 : Colors.black87,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (status == 'pending') ...[
                      ElevatedButton.icon(
                        onPressed: () => controller.updateSessionStatus(sessionId, 'confirmed', date),
                        icon: const Icon(Icons.check, size: 16),
                        label: const Text('Confirm', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => controller.updateSessionStatus(sessionId, 'cancelled', date),
                        icon: const Icon(Icons.cancel, size: 16),
                        label: const Text('Cancel', style: TextStyle(fontSize: 12)),
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                      ),
                    ],
                    if (status == 'confirmed')
                      ElevatedButton.icon(
                        onPressed: () => controller.updateSessionStatus(sessionId, 'completed', date),
                        icon: const Icon(Icons.check_circle, size: 16),
                        label: const Text('Complete', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      ),
                    IconButton(
                      onPressed: () => controller.deleteSession(sessionId, date),
                      icon: const Icon(Icons.delete, color: Colors.red, size: 20),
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
      case 'confirmed':
        return Colors.blue;
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}
