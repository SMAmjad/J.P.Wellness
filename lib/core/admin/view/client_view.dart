//
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:intl/intl.dart';
//
// import '../../services/firebase_service.dart';
// import '../controllers/clients_controller.dart';
//
// class ClientsView extends StatefulWidget {
//   const ClientsView({super.key});
//
//   @override
//   State<ClientsView> createState() => _ClientsViewState();
// }
//
// class _ClientsViewState extends State<ClientsView> {
//   final controller = Get.put(ClientsController());
//
//   @override
//   Widget build(BuildContext context) {
//     final firebaseService = Get.find<FirebaseAdminService>();
//
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Clients Management'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.search),
//             onPressed: () {
//               // Focus on search field
//             },
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Search and Filter Bar
//           Container(
//             padding: const EdgeInsets.all(16),
//             color: Colors.grey.shade50,
//             child: Column(
//               children: [
//                 // Search field
//                 TextField(
//                   controller: controller.searchController,
//                   decoration: InputDecoration(
//                     hintText: 'Search by name or email...',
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
//
//                 // Status filter
//                 Row(
//                   children: [
//                     const Icon(Icons.filter_list, size: 20),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Obx(() => SegmentedButton<String>(
//                         segments: const [
//                           ButtonSegment(
//                             value: 'all',
//                             label: Text('All'),
//                           ),
//                           ButtonSegment(
//                             value: 'active',
//                             label: Text('Active'),
//                           ),
//                           ButtonSegment(
//                             value: 'inactive',
//                             label: Text('Inactive'),
//                           ),
//                         ],
//                         selected: {controller.selectedStatus.value},
//                         onSelectionChanged: (Set<String> newSelection) {
//                           controller.updateStatusFilter(newSelection.first);
//                         },
//                       )),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//
//           // Clients List
//           Expanded(
//             child: StreamBuilder<QuerySnapshot>(
//               stream: firebaseService.getClientsStream(),
//               builder: (context, snapshot) {
//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return const Center(
//                     child: CircularProgressIndicator(),
//                   );
//                 }
//
//                 if (snapshot.hasError) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.error_outline,
//                             size: 64, color: Colors.red.shade300),
//                         const SizedBox(height: 16),
//                         Text('Error: ${snapshot.error}'),
//                       ],
//                     ),
//                   );
//                 }
//
//                 if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.people_outline,
//                             size: 64, color: Colors.grey.shade300),
//                         const SizedBox(height: 16),
//                         Text(
//                           'No clients found',
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 }
//
//                 // Filter clients
//                 final filteredDocs = snapshot.data!.docs.where((doc) {
//                   final data = doc.data() as Map<String, dynamic>;
//                   return controller.matchesFilter(data);
//                 }).toList();
//
//                 if (filteredDocs.isEmpty) {
//                   return Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.search_off,
//                             size: 64, color: Colors.grey.shade300),
//                         const SizedBox(height: 16),
//                         Text(
//                           'No clients match your search',
//                           style: TextStyle(
//                             fontSize: 16,
//                             color: Colors.grey.shade600,
//                           ),
//                         ),
//                       ],
//                     ),
//                   );
//                 }
//
//                 return ListView.builder(
//                   padding: const EdgeInsets.all(16),
//                   itemCount: filteredDocs.length,
//                   itemBuilder: (context, index) {
//                     final doc = filteredDocs[index];
//                     final data = doc.data() as Map<String, dynamic>;
//
//                     return _buildClientCard(doc.id, data);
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
//   Widget _buildClientCard(String clientId, Map<String, dynamic> data) {
//     final firstName = data['firstName'] ?? '';
//     final lastName = data['lastName'] ?? '';
//     final email = data['email'] ?? '';
//     final phone = data['phone'] ?? 'N/A';
//     final status = data['status'] ?? 'active';
//     final createdAt = data['createdAt'] as Timestamp?;
//
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: ExpansionTile(
//         leading: CircleAvatar(
//           backgroundColor: _getStatusColor(status).withOpacity(0.1),
//           child: Icon(
//             Icons.person,
//             color: _getStatusColor(status),
//           ),
//         ),
//         title: Text(
//           '$firstName $lastName',
//           style: const TextStyle(
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//         ),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const SizedBox(height: 4),
//             Text(email),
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
//                 _buildInfoRow(Icons.phone, 'Phone', phone),
//                 const SizedBox(height: 8),
//                 if (createdAt != null)
//                   _buildInfoRow(
//                     Icons.calendar_today,
//                     'Joined',
//                     DateFormat('MMM dd, yyyy').format(createdAt.toDate()),
//                   ),
//                 const SizedBox(height: 16),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.end,
//                   children: [
//                     OutlinedButton.icon(
//                       onPressed: () => _showClientDetails(clientId, data),
//                       icon: const Icon(Icons.visibility, size: 18),
//                       label: const Text('View Details'),
//                     ),
//                     const SizedBox(width: 8),
//                     ElevatedButton.icon(
//                       onPressed: () => controller.deleteClient(
//                         clientId,
//                         '$firstName $lastName',
//                       ),
//                       icon: const Icon(Icons.delete, size: 18),
//                       label: const Text('Delete'),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.red,
//                         foregroundColor: Colors.white,
//                       ),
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
//         Text(
//           '$label: ',
//           style: TextStyle(
//             fontWeight: FontWeight.w600,
//             color: Colors.grey.shade700,
//           ),
//         ),
//         Expanded(
//           child: Text(
//             value,
//             style: TextStyle(color: Colors.grey.shade600),
//           ),
//         ),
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
//       child: Text(
//         status.toUpperCase(),
//         style: TextStyle(
//           color: _getStatusColor(status),
//           fontSize: 11,
//           fontWeight: FontWeight.bold,
//         ),
//       ),
//     );
//   }
//
//   Color _getStatusColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'active':
//         return Colors.green;
//       case 'inactive':
//         return Colors.grey;
//       default:
//         return Colors.blue;
//     }
//   }
//
//   void _showClientDetails(String clientId, Map<String, dynamic> data) {
//     Get.dialog(
//       AlertDialog(
//         title: Text('${data['firstName']} ${data['lastName']}'),
//         content: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _buildDetailRow('Email', data['email'] ?? 'N/A'),
//               _buildDetailRow('Phone', data['phone'] ?? 'N/A'),
//               _buildDetailRow('Status', data['status'] ?? 'active'),
//               if (data['dateOfBirth'] != null)
//                 _buildDetailRow('Date of Birth', data['dateOfBirth']),
//               if (data['address'] != null)
//                 _buildDetailRow('Address', data['address']),
//               if (data['medicalHistory'] != null)
//                 _buildDetailRow('Medical History', data['medicalHistory']),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(),
//             child: const Text('Close'),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildDetailRow(String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               fontWeight: FontWeight.bold,
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: const TextStyle(fontSize: 14),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../services/firebase_service.dart';
import '../controllers/clients_controller.dart';

class ClientsView extends StatefulWidget {
  const ClientsView({super.key});

  @override
  State<ClientsView> createState() => _ClientsViewState();
}

class _ClientsViewState extends State<ClientsView> {
  late final ClientsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ClientsController());
  }

  @override
  Widget build(BuildContext context) {
    final firebaseService = Get.find<FirebaseAdminService>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Clients Management'),
      ),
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
                    hintText: 'Search by name or email...',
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
                Row(
                  children: [
                    const Icon(Icons.filter_list, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Obx(() => SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'all', label: Text('All')),
                            ButtonSegment(value: 'active', label: Text('Active')),
                            ButtonSegment(value: 'inactive', label: Text('Inactive')),
                          ],
                          selected: {controller.selectedStatus.value},
                          onSelectionChanged: (Set<String> newSelection) {
                            controller.updateStatusFilter(newSelection.first);
                          },
                        )),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: firebaseService.getClientsStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
                        const SizedBox(height: 16),
                        Text('Error: ${snapshot.error}'),
                      ],
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'No clients found',
                          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                final filteredDocs = snapshot.data!.docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return controller.matchesFilter(data);
                }).toList();

                if (filteredDocs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          'No clients match your search',
                          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final doc = filteredDocs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildClientCard(doc.id, data);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildClientCard(String clientId, Map<String, dynamic> data) {
  //   final firstName = data['firstName'] ?? '';
  //   final lastName = data['lastName'] ?? '';
  //   final email = data['email'] ?? '';
  //   final phone = data['phone'] ?? 'N/A';
  //   final status = data['status'] ?? 'active';
  //   final createdAt = data['createdAt'] as Timestamp?;
  //
  //   return Card(
  //     margin: const EdgeInsets.only(bottom: 12),
  //     child: ExpansionTile(
  //       tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  //       childrenPadding: EdgeInsets.zero,
  //       leading: CircleAvatar(
  //         backgroundColor: _getStatusColor(status).withOpacity(0.1),
  //         child: Icon(Icons.person, color: _getStatusColor(status), size: 20),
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
  //               _buildInfoRow(Icons.phone, 'Phone', phone),
  //               const SizedBox(height: 8),
  //               if (createdAt != null)
  //                 _buildInfoRow(
  //                   Icons.calendar_today,
  //                   'Joined',
  //                   DateFormat('MMM dd, yyyy').format(createdAt.toDate()),
  //                 ),
  //               const SizedBox(height: 16),
  //               Wrap(
  //                 spacing: 8,
  //                 runSpacing: 8,
  //                 children: [
  //                   OutlinedButton.icon(
  //                     onPressed: () => _showClientDetails(clientId, data),
  //                     icon: const Icon(Icons.visibility, size: 16),
  //                     label: const Text('View', style: TextStyle(fontSize: 12)),
  //                   ),
  //                   ElevatedButton.icon(
  //                     onPressed: () => controller.deleteClient(clientId, '$firstName $lastName'),
  //                     icon: const Icon(Icons.delete, size: 16),
  //                     label: const Text('Delete', style: TextStyle(fontSize: 12)),
  //                     style: ElevatedButton.styleFrom(
  //                       backgroundColor: Colors.red,
  //                       foregroundColor: Colors.white,
  //                     ),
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

  Widget _buildClientCard(String clientId, Map<String, dynamic> data) {
    final name = data['name'] ?? '';
    final email = data['email'] ?? '';
    final phone = data['phone'] ?? 'N/A';
    final isActive = data['isActive'] ?? true;
    final status = isActive ? 'active' : 'inactive';
    final createdAt = data['createdAt'] as Timestamp?;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        childrenPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(status).withOpacity(0.1),
          child: Icon(Icons.person, color: _getStatusColor(status), size: 20),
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
                if (createdAt != null)
                  _buildInfoRow(
                    Icons.calendar_today,
                    'Joined',
                    DateFormat('MMM dd, yyyy').format(createdAt.toDate()),
                  ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _showClientDetails(clientId, data),
                      icon: const Icon(Icons.visibility, size: 16),
                      label: const Text('View', style: TextStyle(fontSize: 12)),
                    ),
                    ElevatedButton.icon(
                      onPressed: () => controller.deleteClient(clientId, name),
                      icon: const Icon(Icons.delete, size: 16),
                      label: const Text('Delete', style: TextStyle(fontSize: 12)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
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

  void _showClientDetails(String clientId, Map<String, dynamic> data) {
    Get.dialog(
      AlertDialog(
        title: Text(data['name'] ?? 'Client Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Email', data['email'] ?? 'N/A'),
              _buildDetailRow('Phone', data['phone'] ?? 'N/A'),
              _buildDetailRow('Status', data['isActive'] == true ? 'Active' : 'Inactive'),
              _buildDetailRow('UID', data['uid'] ?? 'N/A'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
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
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.grey;
      default:
        return Colors.blue;
    }
  }

  // void _showClientDetails(String clientId, Map<String, dynamic> data) {
  //   Get.dialog(
  //     AlertDialog(
  //       title: Text('${data['firstName']} ${data['lastName']}'),
  //       content: SingleChildScrollView(
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             _buildDetailRow('Email', data['email'] ?? 'N/A'),
  //             _buildDetailRow('Phone', data['phone'] ?? 'N/A'),
  //             _buildDetailRow('Status', data['status'] ?? 'active'),
  //             if (data['dateOfBirth'] != null) _buildDetailRow('Date of Birth', data['dateOfBirth']),
  //             if (data['address'] != null) _buildDetailRow('Address', data['address']),
  //             if (data['medicalHistory'] != null) _buildDetailRow('Medical History', data['medicalHistory']),
  //           ],
  //         ),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: const Text('Close'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
