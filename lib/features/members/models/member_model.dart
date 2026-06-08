import 'package:cloud_firestore/cloud_firestore.dart';

/// Member domain model – maps 1:1 to Firestore [members] collection.
class MemberModel {
  final String id;
  final String memberId;   // Unique club-assigned member ID
  final String fullName;
  final int age;
  final String mobileNumber;
  final bool isActive;
  final double walletBalance;
  final String? qrCodeData;  // Base64 / URL stored after QR generation
  final DateTime joinedAt;
  final DateTime updatedAt;

  const MemberModel({
    required this.id,
    required this.memberId,
    required this.fullName,
    required this.age,
    required this.mobileNumber,
    required this.isActive,
    this.walletBalance = 0.0,
    this.qrCodeData,
    required this.joinedAt,
    required this.updatedAt,
  });

  factory MemberModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return MemberModel(
      id: doc.id,
      memberId: data['memberId'] as String? ?? '',
      fullName: data['fullName'] as String? ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      mobileNumber: data['mobileNumber'] as String? ?? '',
      isActive: data['isActive'] as bool? ?? true,
      walletBalance: (data['walletBalance'] as num?)?.toDouble() ?? 0.0,
      qrCodeData: data['qrCodeData'] as String?,
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'memberId': memberId,
        'fullName': fullName,
        'age': age,
        'mobileNumber': mobileNumber,
        'isActive': isActive,
        'walletBalance': walletBalance,
        if (qrCodeData != null) 'qrCodeData': qrCodeData,
        'joinedAt': Timestamp.fromDate(joinedAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  MemberModel copyWith({
    String? fullName,
    int? age,
    String? mobileNumber,
    bool? isActive,
    double? walletBalance,
    String? qrCodeData,
  }) =>
      MemberModel(
        id: id,
        memberId: memberId,
        fullName: fullName ?? this.fullName,
        age: age ?? this.age,
        mobileNumber: mobileNumber ?? this.mobileNumber,
        isActive: isActive ?? this.isActive,
        walletBalance: walletBalance ?? this.walletBalance,
        qrCodeData: qrCodeData ?? this.qrCodeData,
        joinedAt: joinedAt,
        updatedAt: DateTime.now(),
      );
}
