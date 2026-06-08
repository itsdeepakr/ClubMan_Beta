import 'package:cloud_firestore/cloud_firestore.dart';

/// An amenity definition record (pool, badminton court, guest room).
class AmenityModel {
  final String id;
  final String name;     // Swimming Pool | Guest Room | Badminton Court
  final String type;
  final int totalSlots;
  final bool isActive;

  const AmenityModel({
    required this.id,
    required this.name,
    required this.type,
    required this.totalSlots,
    this.isActive = true,
  });

  factory AmenityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AmenityModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      type: data['type'] as String? ?? '',
      totalSlots: (data['totalSlots'] as num?)?.toInt() ?? 1,
      isActive: data['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'type': type,
        'totalSlots': totalSlots,
        'isActive': isActive,
      };
}

/// A single amenity booking record.
class AmenityBookingModel {
  final String id;
  final String amenityId;
  final String amenityName;
  final String memberId;
  final String memberName;
  final DateTime date;
  final String timeSlot;      // e.g., "09:00 - 10:00"
  final String status;        // Confirmed | Cancelled
  final DateTime bookedAt;

  const AmenityBookingModel({
    required this.id,
    required this.amenityId,
    required this.amenityName,
    required this.memberId,
    required this.memberName,
    required this.date,
    required this.timeSlot,
    required this.status,
    required this.bookedAt,
  });

  factory AmenityBookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AmenityBookingModel(
      id: doc.id,
      amenityId: data['amenityId'] as String? ?? '',
      amenityName: data['amenityName'] as String? ?? '',
      memberId: data['memberId'] as String? ?? '',
      memberName: data['memberName'] as String? ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      timeSlot: data['timeSlot'] as String? ?? '',
      status: data['status'] as String? ?? 'Confirmed',
      bookedAt: (data['bookedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'amenityId': amenityId,
        'amenityName': amenityName,
        'memberId': memberId,
        'memberName': memberName,
        'date': Timestamp.fromDate(date),
        'timeSlot': timeSlot,
        'status': status,
        'bookedAt': Timestamp.fromDate(bookedAt),
      };
}
