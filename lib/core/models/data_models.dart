
// Model
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Session {
  final String therapistName;
  final String country;
  final String profileImage;
  final DateTime dateTime;
  final bool canRebook;
  final bool isPast;

  Session({
    required this.therapistName,
    required this.country,
    required this.profileImage,
    required this.dateTime,
    this.canRebook = true,
    this.isPast = false,
  });
}

// class SessionModel {
//   final int id;
//   final String clientName;
//   final String clientImage;
//   final String sessionType;
//   final int duration;
//   final DateTime dateTime;
//   final String location;
//   final String status; // upcoming, completed, cancelled
//   final double amount;
//
//   SessionModel({
//     required this.id,
//     required this.clientName,
//     required this.clientImage,
//     required this.sessionType,
//     required this.duration,
//     required this.dateTime,
//     required this.location,
//     required this.status,
//     required this.amount,
//   });
//
//   String get formattedDate {
//     final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
//     return '${months[dateTime.month - 1]} ${dateTime.day}';
//   }
//
//   String get formattedTime {
//     final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
//     final period = dateTime.hour >= 12 ? 'PM' : 'AM';
//     final minute = dateTime.minute.toString().padLeft(2, '0');
//     return '$hour:$minute $period';
//   }
//
//   String get timeSlot {
//     final endTime = dateTime.add(Duration(minutes: duration));
//     final endHour = endTime.hour > 12 ? endTime.hour - 12 : endTime.hour;
//     final endPeriod = endTime.hour >= 12 ? 'PM' : 'AM';
//     final endMinute = endTime.minute.toString().padLeft(2, '0');
//     return '${formattedTime} - $endHour:$endMinute $endPeriod';
//   }
// }

class SessionModel {
  final String id;
  final String clientId;
  final String clientName;
  final String clientImage;
  final String sessionType;
  final DateTime date;
  final int duration;
  final String location;
  final String locationAddress;
  final double amount;
  final String status;
  final String notes;
  final String therapistId;
  final int? rating;

  SessionModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.clientImage,
    required this.sessionType,
    required this.date,
    required this.duration,
    required this.location,
    required this.locationAddress,
    required this.amount,
    required this.status,
    this.notes = '',
    this.therapistId = '',
    this.rating,
  });

  /// A confirmed session whose start time has passed is effectively done.
  bool get isFinished =>
      status == 'completed' ||
      (status == 'confirmed' && date.isBefore(DateTime.now()));

  String get formattedDate {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final sessionDay = DateTime(date.year, date.month, date.day);

    if (sessionDay == today) {
      return 'Today';
    } else if (sessionDay == tomorrow) {
      return 'Tomorrow';
    } else {
      return DateFormat('MMM d, yyyy').format(date);
    }
  }

  String get formattedTime {
    return DateFormat('h:mm a').format(date);
  }

  String get timeSlot {
    final endTime = date.add(Duration(minutes: duration));
    return '${DateFormat('h:mm a').format(date)} - ${DateFormat('h:mm a').format(endTime)}';
  }

  String get statusBadgeText {
    switch (status.toLowerCase()) {
      case 'pending':
        return 'Pending';
      case 'confirmed':
        return 'Confirmed';
      case 'completed':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  Color get statusColor {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class TimeSlot {
  final String start;
  final String end;
  bool enabled;

  TimeSlot({
    required this.start,
    required this.end,
    required this.enabled,
  });
}

class DayAvailability {
  final String day;
  final List<TimeSlot> slots;

  DayAvailability({
    required this.day,
    required this.slots,
  });
}

class ClientFeedback {
  final String id;
  final String clientName;
  final String clientImage;
  final String date;
  final String location;
  final String duration;
  String note;
  String? rating;
  bool violation;
  bool submitted;

  ClientFeedback({
    required this.id,
    required this.clientName,
    required this.clientImage,
    required this.date,
    required this.location,
    required this.duration,
    this.note = '',
    this.rating,
    this.violation = false,
    this.submitted = false,
  });
}

class ClientProfile {
  String uid;
  String name;
  String email;
  String phone;
  String address;
  String profileImage;
  List<String> savedAddresses;
  List<String> paymentMethods;
  bool notificationsEnabled;
  String language;
  String role;
  DateTime? createdAt;
  DateTime? updatedAt;

  ClientProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    this.profileImage = '',
    required this.savedAddresses,
    required this.paymentMethods,
    required this.notificationsEnabled,
    required this.language,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory ClientProfile.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ClientProfile(
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      profileImage: data['profileImage'] ?? '',
      savedAddresses: List<String>.from(data['savedAddresses'] ?? []),
      paymentMethods: List<String>.from(data['paymentMethods'] ?? []),
      notificationsEnabled: data['notificationsEnabled'] ?? true,
      language: data['language'] ?? 'English',
      role: data['role'] ?? 'client',
      createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : null,
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'profileImage': profileImage,
      'savedAddresses': savedAddresses,
      'paymentMethods': paymentMethods,
      'notificationsEnabled': notificationsEnabled,
      'language': language,
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

// Models
class MassageType {
  final String name;
  final IconData icon;

  MassageType({required this.name, required this.icon});
}

// class Therapist {
//   String uid;
//   String name;
//   String email;
//   String phone;
//   String address;
//   String bio;
//   int yearsOfExperience;
//   double serviceRadius;
//   List<String> massageTypes;
//   bool isActive;
//   bool isApproved;
//   double? latitude;
//   double? longitude;
//   double rating;
//   int totalBookings;
//   String profileImage;
//   Map<String, int> pricing; // duration -> price
//
//   Therapist({
//     required this.uid,
//     required this.name,
//     required this.email,
//     required this.phone,
//     required this.address,
//     required this.bio,
//     required this.yearsOfExperience,
//     required this.serviceRadius,
//     required this.massageTypes,
//     required this.isActive,
//     required this.isApproved,
//     this.latitude,
//     this.longitude,
//     required this.rating,
//     required this.totalBookings,
//     this.profileImage = '',
//     required this.pricing,
//   });
//
//   factory Therapist.fromFirestore(DocumentSnapshot doc) {
//     final data = doc.data() as Map<String, dynamic>;
//
//     return Therapist(
//         uid: data['uid'] ?? '',
//         name: data['name'] ?? '',
//         email: data['email'] ?? '',
//         phone: data['phone'] ?? '',
//         address: data['address'] ?? '',
//         bio: data['bio'] ?? '',
//
//         yearsOfExperience: (data['yearsOfExperience'] as num?)?.toInt() ?? 0,
//
//         serviceRadius: (data['serviceRadius'] as num?)?.toDouble() ?? 5.0,
//
//         massageTypes: List<String>.from(data['massageTypes'] ?? []),
//
//         isActive: data['isActive'] ?? true,
//         isApproved: data['isApproved'] ?? false,
//
//         latitude: (data['latitude'] as num?)?.toDouble(),
//         longitude: (data['longitude'] as num?)?.toDouble(),
//
//         rating: (data['rating'] as num?)?.toDouble() ?? 0.0,
//
//         totalBookings: (data['totalBookings'] as num?)?.toInt() ?? 0,
//
//         profileImage: data['profileImage'] ?? '',
//         pricing: Map<String, int>.from(data['pricing'] ?? {
//           '60': 100,
//           '90': 150,
//           '120': 200,
//         })
//     );
//   }
//
// }


// factory Therapist.fromFirestore(DocumentSnapshot doc) {
  //   Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
  //   return Therapist(
  //     uid: data['uid'] ?? '',
  //     name: data['name'] ?? '',
  //     email: data['email'] ?? '',
  //     phone: data['phone'] ?? '',
  //     address: data['address'] ?? '',
  //     bio: data['bio'] ?? '',
  //     yearsOfExperience: data['yearsOfExperience'] ?? 0,
  //     serviceRadius: (data['serviceRadius'] ?? 5).toDouble(),
  //     massageTypes: List<String>.from(data['massageTypes'] ?? []),
  //     isActive: data['isActive'] ?? true,
  //     isApproved: data['isApproved'] ?? false,
  //     latitude: data['latitude'],
  //     longitude: data['longitude'],
  //     rating: (data['rating'] ?? 0).toDouble(),
  //     totalBookings: data['totalBookings'] ?? 0,
  //     profileImage: data['profileImage'] ?? '',
  //   );
  // }


class TherapistProfile {
  String uid;
  String profileImage;
  String name;
  String email;
  String phone;
  String address;
  String bio;
  dynamic yearsOfExperience;
  dynamic serviceRadius;
  List<String> massageTypes;
  Map<String, int> pricing; // duration -> price
  bool isActive;
  bool isApproved;
  double? latitude;
  double? longitude;
  dynamic rating;
  dynamic totalBookings;
  String role;
  DateTime? createdAt;
  DateTime? updatedAt;

  TherapistProfile({
    required this.uid,
    this.profileImage = '',
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.bio,
    required this.yearsOfExperience,
    required this.serviceRadius,
    required this.massageTypes,
    required this.pricing,
    required this.isActive,
    required this.isApproved,
    this.latitude,
    this.longitude,
    required this.rating,
    required this.totalBookings,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory TherapistProfile.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TherapistProfile(
      uid: data['uid'] ?? '',
      profileImage: data['profileImage'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      bio: data['bio'] ?? '',
      yearsOfExperience: data['yearsOfExperience'] ?? 0,
      serviceRadius: data['serviceRadius'] ?? 5,
      massageTypes: List<String>.from(data['massageTypes'] ?? []),
      pricing: Map<String, int>.from(data['pricing'] ?? {
        '60': 100,
        '90': 150,
      }),
      isActive: data['isActive'] ?? true,
      isApproved: data['isApproved'] ?? false,
      latitude: data['latitude'],
      longitude: data['longitude'],
      rating: data['rating'] ?? 0,
      totalBookings: data['totalBookings'] ?? 0,
      role: data['role'] ?? 'therapist',
      createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : null,
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'bio': bio,
      'yearsOfExperience': yearsOfExperience,
      'serviceRadius': serviceRadius,
      'massageTypes': massageTypes,
      'pricing': pricing,
      'isActive': isActive,
      'isApproved': isApproved,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'totalBookings': totalBookings,
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}

/*class TherapistProfile {
  String uid;
  String name;
  String email;
  String phone;
  String address;
  String bio;
  dynamic yearsOfExperience;
  dynamic serviceRadius;
  List<String> massageTypes;
  bool isActive;
  bool isApproved;
  double? latitude;
  double? longitude;
  dynamic rating;
  dynamic totalBookings;
  String role;
  DateTime? createdAt;
  DateTime? updatedAt;

  TherapistProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.bio,
    required this.yearsOfExperience,
    required this.serviceRadius,
    required this.massageTypes,
    required this.isActive,
    required this.isApproved,
    this.latitude,
    this.longitude,
    required this.rating,
    required this.totalBookings,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory TherapistProfile.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TherapistProfile(
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      bio: data['bio'] ?? '',
      yearsOfExperience: data['yearsOfExperience'] ?? 0,
      serviceRadius: data['serviceRadius'] ?? 5,
      massageTypes: List<String>.from(data['massageTypes'] ?? []),
      isActive: data['isActive'] ?? true,
      isApproved: data['isApproved'] ?? false,
      latitude: data['latitude'],
      longitude: data['longitude'],
      rating: data['rating'] ?? 0,
      totalBookings: data['totalBookings'] ?? 0,
      role: data['role'] ?? 'therapist',
      createdAt: data['createdAt'] != null ? (data['createdAt'] as Timestamp).toDate() : null,
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'bio': bio,
      'yearsOfExperience': yearsOfExperience,
      'serviceRadius': serviceRadius,
      'massageTypes': massageTypes,
      'isActive': isActive,
      'isApproved': isApproved,
      'latitude': latitude,
      'longitude': longitude,
      'rating': rating,
      'totalBookings': totalBookings,
      'role': role,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }
}*/

class TherapistDetails {
  String uid;
  String name;
  String email;
  String phone;
  String address;
  String bio;
  int yearsOfExperience;
  int serviceRadius;
  List<String> specialties;
  bool isActive;
  bool isApproved;
  double rating;
  int totalBookings;
  String profileImage;
  Map<String, int> pricing; // duration -> price

  TherapistDetails({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.bio,
    required this.yearsOfExperience,
    required this.serviceRadius,
    required this.specialties,
    required this.isActive,
    required this.isApproved,
    required this.rating,
    required this.totalBookings,
    this.profileImage = '',
    required this.pricing,
  });

  factory TherapistDetails.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TherapistDetails(
      uid: data['uid'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
      bio: data['bio'] ?? '',
      yearsOfExperience: data['yearsOfExperience'] ?? 0,
      serviceRadius: data['serviceRadius'] ?? 5,
      specialties: List<String>.from(data['massageTypes'] ?? []),
      isActive: data['isActive'] ?? true,
      isApproved: data['isApproved'] ?? false,
      rating: (data['rating'] ?? 0).toDouble(),
      totalBookings: data['totalBookings'] ?? 0,
      profileImage: data['profileImage'] ?? '',
      pricing: Map<String, int>.from(data['pricing'] ?? {
        '60': 100,
        '90': 150,
        '120': 200,
      }),
    );
  }
}