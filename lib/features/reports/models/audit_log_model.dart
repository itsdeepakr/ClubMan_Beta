import 'package:cloud_firestore/cloud_firestore.dart';

/// Immutable audit log record written for every state-changing operation.
class AuditLogModel {
  final String id;
  final String eventType;
  final String performedBy;  // UID of the authenticated user
  final String description;
  final Map<String, dynamic> metadata;
  final DateTime timestamp;

  const AuditLogModel({
    required this.id,
    required this.eventType,
    required this.performedBy,
    required this.description,
    required this.metadata,
    required this.timestamp,
  });

  factory AuditLogModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AuditLogModel(
      id: doc.id,
      eventType: data['eventType'] as String? ?? '',
      performedBy: data['performedBy'] as String? ?? '',
      description: data['description'] as String? ?? '',
      metadata:
          (data['metadata'] as Map<String, dynamic>?) ?? {},
      timestamp:
          (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'eventType': eventType,
        'performedBy': performedBy,
        'description': description,
        'metadata': metadata,
        'timestamp': Timestamp.fromDate(timestamp),
      };
}

/// Compiled end-of-day financial summary.
class DailyReportModel {
  final String id;
  final DateTime date;
  final double subscriptionRevenue;
  final double barRevenue;
  final double guestEntryRevenue;
  final double totalRevenue;
  final int totalGuestEntries;
  final int totalLiquorOrders;
  final int newMembersRegistered;
  final bool whatsappSent;
  final DateTime generatedAt;

  const DailyReportModel({
    required this.id,
    required this.date,
    required this.subscriptionRevenue,
    required this.barRevenue,
    required this.guestEntryRevenue,
    required this.totalRevenue,
    required this.totalGuestEntries,
    required this.totalLiquorOrders,
    required this.newMembersRegistered,
    this.whatsappSent = false,
    required this.generatedAt,
  });

  factory DailyReportModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DailyReportModel(
      id: doc.id,
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      subscriptionRevenue:
          (data['subscriptionRevenue'] as num?)?.toDouble() ?? 0.0,
      barRevenue: (data['barRevenue'] as num?)?.toDouble() ?? 0.0,
      guestEntryRevenue:
          (data['guestEntryRevenue'] as num?)?.toDouble() ?? 0.0,
      totalRevenue: (data['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      totalGuestEntries:
          (data['totalGuestEntries'] as num?)?.toInt() ?? 0,
      totalLiquorOrders:
          (data['totalLiquorOrders'] as num?)?.toInt() ?? 0,
      newMembersRegistered:
          (data['newMembersRegistered'] as num?)?.toInt() ?? 0,
      whatsappSent: data['whatsappSent'] as bool? ?? false,
      generatedAt:
          (data['generatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'date': Timestamp.fromDate(date),
        'subscriptionRevenue': subscriptionRevenue,
        'barRevenue': barRevenue,
        'guestEntryRevenue': guestEntryRevenue,
        'totalRevenue': totalRevenue,
        'totalGuestEntries': totalGuestEntries,
        'totalLiquorOrders': totalLiquorOrders,
        'newMembersRegistered': newMembersRegistered,
        'whatsappSent': whatsappSent,
        'generatedAt': Timestamp.fromDate(generatedAt),
      };
}
