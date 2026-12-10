import 'dart:async';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:workmanager/workmanager.dart';

import '../../firebase_options.dart';

/// Booking notifications without any paid backend.
///
/// Each event (new request, confirmed, cancelled, ...) is written as a document
/// in the `notifications` collection for the person who should hear about it.
/// The recipient's phone shows it as a system notification:
///  * immediately, while the app is open or in the background, through a
///    Firestore listener;
///  * within ~15 minutes when the app is closed, through an Android
///    WorkManager job that checks for undelivered notifications.
/// The bell icon lists them in the app. `pushed` marks ones already shown on
/// the phone so they never pop up twice.
class NotificationService extends GetxService {
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const _androidDetails = AndroidNotificationDetails(
    'jpw_booking_updates',
    'Booking updates',
    channelDescription: 'New bookings, confirmations, cancellations and reminders',
    importance: Importance.high,
    priority: Priority.high,
  );
  static const _details = NotificationDetails(
    android: _androidDetails,
    iOS: DarwinNotificationDetails(),
  );

  static const _backgroundTask = 'jpw-notification-check';

  static CollectionReference<Map<String, dynamic>> get _collection =>
      FirebaseFirestore.instance.collection('notifications');

  final unreadCount = 0.obs;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subscription;

  /// Sets up the phone notification plugin. Safe to call more than once.
  static Future<void> initPlugin() async {
    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  /// Records a notification for [userId]. Never throws: a failed notification
  /// must not break the booking action that triggered it.
  static Future<void> send({
    required String userId,
    required String title,
    required String body,
    String bookingId = '',
  }) async {
    if (userId.isEmpty) return;
    try {
      await _collection.add({
        'userId': userId,
        'title': title,
        'body': body,
        'bookingId': bookingId,
        'read': false,
        'pushed': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Could not send notification: $e');
    }
  }

  /// Short "Mon, Jan 5 at 3:00 PM" text used in notification bodies.
  static String when(DateTime date) =>
      DateFormat("EEE, MMM d 'at' h:mm a").format(date);

  /// Starts listening for [uid]'s notifications. Called after sign-in.
  Future<void> start(String uid) async {
    await stop();
    if (uid.isEmpty) return;

    await _requestPermission();
    await _scheduleBackgroundCheck();

    _subscription = _collection
        .where('userId', isEqualTo: uid)
        .snapshots()
        .listen((snapshot) async {
      unreadCount.value =
          snapshot.docs.where((d) => d.data()['read'] != true).length;

      final fresh = snapshot.docChanges.where((c) =>
          c.type == DocumentChangeType.added &&
          c.doc.data()?['pushed'] != true);
      if (fresh.isEmpty) return;
      final enabled = await _notificationsEnabled(uid);
      for (final change in fresh) {
        await _showAndMark(change.doc, show: enabled);
      }
    }, onError: (e) => debugPrint('Notification listener error: $e'));
  }

  /// Stops listening and cancels the background check. Called on logout.
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
    unreadCount.value = 0;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await Workmanager().cancelByUniqueName(_backgroundTask);
      } catch (_) {}
    }
  }

  /// Marks all of [uid]'s notifications as read.
  static Future<void> markAllRead(String uid) async {
    final unread = await _collection
        .where('userId', isEqualTo: uid)
        .where('read', isEqualTo: false)
        .get();
    if (unread.docs.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final doc in unread.docs) {
      batch.update(doc.reference, {'read': true});
    }
    await batch.commit();
  }

  /// Shows every notification for the signed-in user that hasn't reached the
  /// phone yet. Used by the background job when the app is closed.
  static Future<void> deliverPending() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final snapshot =
        await _collection.where('userId', isEqualTo: user.uid).get();
    final pending = snapshot.docs.where((d) => d.data()['pushed'] != true);
    if (pending.isEmpty) return;
    final enabled = await _notificationsEnabled(user.uid);
    for (final doc in pending) {
      await _showAndMark(doc, show: enabled);
    }
  }

  static Future<void> _showAndMark(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    required bool show,
  }) async {
    final data = doc.data();
    if (data == null) return;
    try {
      // Claim it first so the listener and the background job can't both
      // show the same notification.
      await doc.reference.update({'pushed': true});
      if (show) {
        await _local.show(
          id: doc.id.hashCode & 0x7fffffff,
          title: data['title'] as String?,
          body: data['body'] as String?,
          notificationDetails: _details,
        );
      }
    } catch (e) {
      debugPrint('Could not show notification: $e');
    }
  }

  static Future<bool> _notificationsEnabled(String uid) async {
    try {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();
      return doc.data()?['notificationsEnabled'] != false;
    } catch (_) {
      return true;
    }
  }

  static Future<void> _requestPermission() async {
    try {
      await _local
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      await _local
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
  }

  static Future<void> _scheduleBackgroundCheck() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Workmanager().registerPeriodicTask(
        _backgroundTask,
        _backgroundTask,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.connected),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      );
    } catch (e) {
      debugPrint('Could not schedule background notification check: $e');
    }
  }
}

/// Entry point for the Android background job (runs without the UI).
@pragma('vm:entry-point')
void notificationCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      DartPluginRegistrant.ensureInitialized();
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      }
      await NotificationService.initPlugin();
      await NotificationService.deliverPending();
    } catch (e) {
      debugPrint('Background notification check failed: $e');
    }
    return true;
  });
}

/// Bell icon with an unread badge; opens the notification list.
class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, this.color = Colors.black});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final service = Get.find<NotificationService>();
    return IconButton(
      tooltip: 'Notifications',
      onPressed: () => Get.to(() => const NotificationsScreen()),
      icon: Obx(() {
        final count = service.unreadCount.value;
        return Badge(
          isLabelVisible: count > 0,
          label: Text(count > 9 ? '9+' : '$count'),
          child: Icon(Icons.notifications_none, color: color),
        );
      }),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final String _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void dispose() {
    // Everything that was on screen has now been seen.
    if (_uid.isNotEmpty) NotificationService.markAllRead(_uid);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Notifications',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('notifications')
            .where('userId', isEqualTo: _uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load notifications'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final at = a.data()['createdAt'] as Timestamp?;
              final bt = b.data()['createdAt'] as Timestamp?;
              return (bt?.millisecondsSinceEpoch ?? 1 << 62)
                  .compareTo(at?.millisecondsSinceEpoch ?? 1 << 62);
            });
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.notifications_off_outlined,
                      size: 56, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  Text('No notifications yet',
                      style: TextStyle(fontSize: 16, color: Colors.grey.shade600)),
                ],
              ),
            );
          }
          return ListView.separated(
            itemCount: docs.length,
            separatorBuilder: (_, __) => Divider(height: 1, color: Colors.grey.shade200),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final unread = data['read'] != true;
              final created = (data['createdAt'] as Timestamp?)?.toDate();
              return ListTile(
                tileColor: unread ? const Color(0xFFF3F8FB) : null,
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFE6F2F7),
                  child: Icon(Icons.event_note, color: Colors.blueGrey.shade700),
                ),
                title: Text(
                  data['title'] ?? '',
                  style: TextStyle(
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Text(data['body'] ?? ''),
                    if (created != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM d, h:mm a').format(created),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
