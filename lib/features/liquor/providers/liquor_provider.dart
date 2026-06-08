import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../reports/models/audit_log_model.dart';
import '../models/liquor_models.dart';

final liquorRepositoryProvider = Provider<LiquorRepository>(
    (ref) => LiquorRepository(ref.read(authServiceProvider)));

class LiquorRepository {
  final AuthService _auth;
  final _db = FirebaseFirestore.instance;

  LiquorRepository(this._auth);

  CollectionReference<Map<String, dynamic>> get _items =>
      _db.collection(AppConstants.colLiquorItems);

  CollectionReference<Map<String, dynamic>> get _orders =>
      _db.collection(AppConstants.colLiquorOrders);

  // ── Items ──────────────────────────────────────────────────────────────────

  Stream<List<LiquorItemModel>> watchItems() => _items
      .where('isAvailable', isEqualTo: true)
      .orderBy('category')
      .snapshots()
      .map((s) => s.docs.map(LiquorItemModel.fromFirestore).toList());

  Stream<List<LiquorItemModel>> watchAllItems() => _items
      .orderBy('category')
      .snapshots()
      .map((s) => s.docs.map(LiquorItemModel.fromFirestore).toList());

  Future<LiquorItemModel> getItem(String id) async {
    final doc = await _items.doc(id).get();
    return LiquorItemModel.fromFirestore(doc);
  }

  Future<void> upsertItem(LiquorItemModel item) async {
    if (item.id.isEmpty) {
      await _items.add(item.toFirestore());
    } else {
      await _items.doc(item.id).set(item.toFirestore(), SetOptions(merge: true));
    }
  }

  Future<void> adjustStock(String itemId, int delta, String reason) async {
    final batch = _db.batch();
    batch.update(_items.doc(itemId), {
      'currentStock': FieldValue.increment(delta),
    });
    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditLiquorAdjust,
        performedBy: _auth.currentUid,
        description: 'Stock adjusted by $delta: $reason',
        metadata: {'itemId': itemId, 'delta': delta, 'reason': reason},
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }

  // ── Orders (KMS) ───────────────────────────────────────────────────────────

  Stream<List<LiquorOrderModel>> watchOrdersByStatus(String status) => _orders
      .where('status', isEqualTo: status)
      .orderBy('createdAt', descending: false)
      .snapshots()
      .map((s) => s.docs.map(LiquorOrderModel.fromFirestore).toList());

  Stream<List<LiquorOrderModel>> watchActiveOrders() => _orders
      .where('status', whereIn: [
        AppConstants.orderPending,
        AppConstants.orderPreparing,
      ])
      .orderBy('createdAt', descending: false)
      .snapshots()
      .map((s) => s.docs.map(LiquorOrderModel.fromFirestore).toList());

  Future<void> placeOrder(LiquorOrderModel order) async {
    final batch = _db.batch();
    final orderRef = _orders.doc();

    batch.set(orderRef, order.toFirestore());

    // Deduct stock for each item
    for (final item in order.items) {
      batch.update(_items.doc(item.itemId), {
        'currentStock': FieldValue.increment(-item.quantity),
      });
    }

    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditLiquorSale,
        performedBy: _auth.currentUid,
        description:
            'Order placed by ${order.memberName} — ₹${order.totalAmount}',
        metadata: {
          'memberId': order.memberId,
          'total': order.totalAmount,
          'items': order.items.length,
        },
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    final updates = <String, dynamic>{'status': newStatus};
    if (newStatus == AppConstants.orderDispatched) {
      updates['fulfilledAt'] = FieldValue.serverTimestamp();
    }
    await _orders.doc(orderId).update(updates);
  }
}

// ── Providers ──────────────────────────────────────────────────────────────────

final liquorItemsStreamProvider = StreamProvider<List<LiquorItemModel>>((ref) {
  return ref.watch(liquorRepositoryProvider).watchAllItems();
});

final activeOrdersStreamProvider =
    StreamProvider<List<LiquorOrderModel>>((ref) {
  return ref.watch(liquorRepositoryProvider).watchActiveOrders();
});

final ordersByStatusProvider =
    StreamProvider.family<List<LiquorOrderModel>, String>((ref, status) {
  return ref.watch(liquorRepositoryProvider).watchOrdersByStatus(status);
});
