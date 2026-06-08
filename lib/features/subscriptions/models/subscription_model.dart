import 'package:cloud_firestore/cloud_firestore.dart';

/// Tracks a single subscription/fee payment record per member per period.
class SubscriptionModel {
  final String id;
  final String memberId;
  final String memberName;
  final double amount;
  final String status; // Paid | Pending | Overdue
  final DateTime dueDate;
  final DateTime? paidAt;
  final String? transactionRef;

  const SubscriptionModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.amount,
    required this.status,
    required this.dueDate,
    this.paidAt,
    this.transactionRef,
  });

  factory SubscriptionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SubscriptionModel(
      id: doc.id,
      memberId: data['memberId'] as String? ?? '',
      memberName: data['memberName'] as String? ?? '',
      amount: (data['amount'] as num?)?.toDouble() ?? 100.0,
      status: data['status'] as String? ?? 'Pending',
      dueDate: (data['dueDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paidAt: (data['paidAt'] as Timestamp?)?.toDate(),
      transactionRef: data['transactionRef'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'memberId': memberId,
        'memberName': memberName,
        'amount': amount,
        'status': status,
        'dueDate': Timestamp.fromDate(dueDate),
        if (paidAt != null) 'paidAt': Timestamp.fromDate(paidAt!),
        if (transactionRef != null) 'transactionRef': transactionRef,
      };

  bool get isOverdue =>
      status != 'Paid' && dueDate.isBefore(DateTime.now());

  double get outstandingBalance => status == 'Paid' ? 0.0 : amount;
}
