
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'notification_service.dart';

class FirebaseAdminService extends GetxService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  FirebaseAuth get auth => _auth;
  FirebaseFirestore get firestore => _firestore;

  User? get currentUser => _auth.currentUser;
  Rx<User?> get user => Rx<User?>(_auth.currentUser);

  @override
  void onInit() {
    super.onInit();
    _auth.authStateChanges().listen((User? user) {
      this.user.value = user;
    });
  }

  Future<bool> isAdmin(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('admins')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking admin status: $e');
      return false;
    }
  }

  Future<UserCredential> signInWithEmailAndPassword(
      String email,
      String password,
      ) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final isAdminUser = await isAdmin(email);
      if (!isAdminUser) {
        await _auth.signOut();
        throw Exception('You do not have admin privileges');
      }

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get all clients from users collection where role = 'client'
  Stream<QuerySnapshot> getClientsStream() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'client')
        .snapshots();
  }

  // Get all therapists from users collection where role = 'therapist'
  Stream<QuerySnapshot> getTherapistsStream() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'therapist')
        .snapshots();
  }

  // Get all sessions from bookings collection
  Stream<QuerySnapshot> getSessionsStream() {
    return _firestore
        .collection('bookings')
        .snapshots();
  }

  // Get pending therapists (isApproved = false, role = 'therapist')
  Stream<QuerySnapshot> getPendingTherapistsStream() {
    return _firestore
        .collection('users')
        .where('role', isEqualTo: 'therapist')
        .where('isApproved', isEqualTo: false)
        .snapshots();
  }

  // Approve therapist
  Future<void> approveTherapist(String therapistId) async {
    try {
      await _firestore.collection('users').doc(therapistId).update({
        'isApproved': true,
        // Re-activate in case this therapist had been rejected before.
        'isActive': true,
        'approvedAt': FieldValue.serverTimestamp(),
        'approvedBy': currentUser?.email ?? '',
      });
      await NotificationService.send(
        userId: therapistId,
        title: 'You\'re approved!',
        body: 'Your JP Wellness profile is live. Clients can now book you.',
      );
    } catch (e) {
      rethrow;
    }
  }

  // Reject therapist
  Future<void> rejectTherapist(String therapistId) async {
    try {
      await _firestore.collection('users').doc(therapistId).update({
        'isApproved': false,
        'isActive': false,
        'rejectedAt': FieldValue.serverTimestamp(),
        'rejectedBy': currentUser?.email ?? '',
      });
      await NotificationService.send(
        userId: therapistId,
        title: 'Application not approved',
        body: 'Your JP Wellness application was not approved. Please contact support for details.',
      );
    } catch (e) {
      rethrow;
    }
  }

  // Delete client
  Future<void> deleteClient(String clientId) async {
    try {
      await _firestore.collection('users').doc(clientId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Delete therapist
  Future<void> deleteTherapist(String therapistId) async {
    try {
      await _firestore.collection('users').doc(therapistId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Update session status
  Future<void> updateSessionStatus(String sessionId, String status) async {
    try {
      await _firestore.collection('bookings').doc(sessionId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  // Delete session
  Future<void> deleteSession(String sessionId) async {
    try {
      await _firestore.collection('bookings').doc(sessionId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Get client by ID
  Future<DocumentSnapshot> getClient(String clientId) async {
    return await _firestore.collection('users').doc(clientId).get();
  }

  // Get therapist by ID
  Future<DocumentSnapshot> getTherapist(String therapistId) async {
    return await _firestore.collection('users').doc(therapistId).get();
  }

  // Get statistics
  Future<Map<String, int>> getStatistics() async {
    try {
      final usersSnapshot = await _firestore.collection('users').get();
      final bookingsSnapshot = await _firestore.collection('bookings').get();

      final clients = usersSnapshot.docs.where((doc) {
        final data = doc.data();
        return data['role'] == 'client';
      }).toList();

      final therapists = usersSnapshot.docs.where((doc) {
        final data = doc.data();
        return data['role'] == 'therapist';
      }).toList();

      final pendingTherapists = therapists.where((doc) {
        final data = doc.data();
        return data['isApproved'] == false;
      }).length;

      final approvedTherapists = therapists.where((doc) {
        final data = doc.data();
        return data['isApproved'] == true;
      }).length;

      final pendingSessions = bookingsSnapshot.docs.where((doc) {
        final data = doc.data();
        return data['status'] == 'pending';
      }).length;

      final completedSessions = bookingsSnapshot.docs.where((doc) {
        final data = doc.data();
        return data['status'] == 'completed';
      }).length;

      return {
        'totalClients': clients.length,
        'totalTherapists': therapists.length,
        'pendingTherapists': pendingTherapists,
        'approvedTherapists': approvedTherapists,
        'totalSessions': bookingsSnapshot.docs.length,
        'pendingSessions': pendingSessions,
        'completedSessions': completedSessions,
      };
    } catch (e) {
      print('Error getting statistics: $e');
      return {
        'totalClients': 0,
        'totalTherapists': 0,
        'pendingTherapists': 0,
        'approvedTherapists': 0,
        'totalSessions': 0,
        'pendingSessions': 0,
        'completedSessions': 0,
      };
    }
  }
}
