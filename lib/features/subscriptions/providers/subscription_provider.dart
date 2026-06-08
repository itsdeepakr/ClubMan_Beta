import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../reports/models/audit_log_model.dart';
import '../models/subscription_model.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>(
    (ref) => SubscriptionRepository(ref.read(authServiceProvider)));

class SubscriptionRepository {
  final AuthService _auth;
  final _db = FirebaseFirestore.instance;

  SubscriptionRepository(this._auth);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(AppConstants.colSubscriptions);

  /// Stream of all subscriptions ordered by status then due date.
  Stream<List<SubscriptionModel>> watchSubscriptions() => _col
      .orderBy('dueDate', descending: false)
      .snapshots()
      .map((s) => s.docs.map(SubscriptionModel.fromFirestore).toList());

  /// Create a pending subscription for a new member (100 INR fixed).
  Future<void> createSubscription({
    required String memberId,
    required String memberName,
  }) async {
    final batch = _db.batch();
    final docRef = _col.doc();
    final dueDate = DateTime.now();

    batch.set(docRef, SubscriptionModel(
      id: '',
      memberId: memberId,
      memberName: memberName,
      amount: AppConstants.memberRegistrationFee,
      status: AppConstants.statusPending,
      dueDate: dueDate,
    ).toFirestore());

    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditSubscription,
        performedBy: _auth.currentUid,
        description: 'Subscription created for $memberName',
        metadata: {'memberId': memberId, 'amount': AppConstants.memberRegistrationFee},
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }

  /// Mark a subscription as paid.
  Future<void> markAsPaid(String subscriptionId, String memberName) async {
    final batch = _db.batch();
    batch.update(_col.doc(subscriptionId), {
      'status': AppConstants.statusPaid,
      'paidAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditSubscription,
        performedBy: _auth.currentUid,
        description: 'Subscription marked Paid for $memberName',
        metadata: {'subscriptionId': subscriptionId},
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }
}

// ── Providers ──────────────────────────────────────────────────────────────────

final subscriptionsStreamProvider =
    StreamProvider<List<SubscriptionModel>>((ref) {
  return ref.watch(subscriptionRepositoryProvider).watchSubscriptions();
});
