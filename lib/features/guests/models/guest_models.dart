import 'package:cloud_firestore/cloud_firestore.dart';

/// A single guest entry log record.
class GuestEntryModel {
  final String id;
  final String hostMemberId;
  final String hostMemberName;
  final String guestName;
  final String guestMobile;
  final String idProof;       // Always stored as masked placeholder
  final String entryZone;     // Cards Section | General
  final double entryFee;
  final DateTime checkInAt;
  final DateTime? checkOutAt;
  final String dayOfWeek;

  const GuestEntryModel({
    required this.id,
    required this.hostMemberId,
    required this.hostMemberName,
    required this.guestName,
    required this.guestMobile,
    required this.idProof,
    required this.entryZone,
    required this.entryFee,
    required this.checkInAt,
    this.checkOutAt,
    required this.dayOfWeek,
  });

  factory GuestEntryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GuestEntryModel(
      id: doc.id,
      hostMemberId: data['hostMemberId'] as String? ?? '',
      hostMemberName: data['hostMemberName'] as String? ?? '',
      guestName: data['guestName'] as String? ?? '',
      guestMobile: data['guestMobile'] as String? ?? '',
      idProof: data['idProof'] as String? ?? '[Aadhaar Redacted]',
      entryZone: data['entryZone'] as String? ?? 'General',
      entryFee: (data['entryFee'] as num?)?.toDouble() ?? 0.0,
      checkInAt:
          (data['checkInAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkOutAt: (data['checkOutAt'] as Timestamp?)?.toDate(),
      dayOfWeek: data['dayOfWeek'] as String? ?? '',
    );
  }

  Map<String, dynamic> toFirestore() => {
        'hostMemberId': hostMemberId,
        'hostMemberName': hostMemberName,
        'guestName': guestName,
        'guestMobile': guestMobile,
        'idProof': idProof,
        'entryZone': entryZone,
        'entryFee': entryFee,
        'checkInAt': Timestamp.fromDate(checkInAt),
        if (checkOutAt != null)
          'checkOutAt': Timestamp.fromDate(checkOutAt!),
        'dayOfWeek': dayOfWeek,
      };
}

/// Configurable fee rule per day of week, per zone.
class GuestFeeRuleModel {
  final String id;
  final int weekday;     // 1=Mon … 7=Sun
  final String zone;    // Cards Section | General
  final double fee;

  const GuestFeeRuleModel({
    required this.id,
    required this.weekday,
    required this.zone,
    required this.fee,
  });

  factory GuestFeeRuleModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GuestFeeRuleModel(
      id: doc.id,
      weekday: (data['weekday'] as num?)?.toInt() ?? 1,
      zone: data['zone'] as String? ?? 'General',
      fee: (data['fee'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'weekday': weekday,
        'zone': zone,
        'fee': fee,
      };
}
