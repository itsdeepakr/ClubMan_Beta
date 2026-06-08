import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../reports/models/audit_log_model.dart';
import '../models/guest_models.dart';

final guestRepositoryProvider = Provider<GuestRepository>(
    (ref) => GuestRepository(ref.read(authServiceProvider)));

class GuestRepository {
  final AuthService _auth;
  final _db = FirebaseFirestore.instance;

  GuestRepository(this._auth);

  CollectionReference<Map<String, dynamic>> get _entries =>
      _db.collection(AppConstants.colGuestEntries);
  CollectionReference<Map<String, dynamic>> get _feeRules =>
      _db.collection(AppConstants.colGuestFeeRules);

  // ── Fee Rules ──────────────────────────────────────────────────────────────

  /// Fetch the active fee for a given weekday (1–7) and zone.
  Future<double> getFeeForToday(String zone) async {
    final weekday = DateTime.now().weekday; // 1=Mon … 7=Sun
    final snapshot = await _feeRules
        .where('weekday', isEqualTo: weekday)
        .where('zone', isEqualTo: zone)
        .limit(1)
        .get();
    if (snapshot.docs.isEmpty) return 0.0;
    return GuestFeeRuleModel.fromFirestore(snapshot.docs.first).fee;
  }

  /// Stream of all fee rules (for admin config).
  Stream<List<GuestFeeRuleModel>> watchFeeRules() => _feeRules
      .orderBy('weekday')
      .snapshots()
      .map((s) => s.docs.map(GuestFeeRuleModel.fromFirestore).toList());

  Future<void> upsertFeeRule(GuestFeeRuleModel rule) async {
    if (rule.id.isEmpty) {
      await _feeRules.add(rule.toFirestore());
    } else {
      await _feeRules
          .doc(rule.id)
          .set(rule.toFirestore(), SetOptions(merge: true));
    }
  }

  // ── Guest Entries ──────────────────────────────────────────────────────────

  Future<void> checkIn(GuestEntryModel entry) async {
    final batch = _db.batch();
    batch.set(_entries.doc(), entry.toFirestore());
    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditGuestEntry,
        performedBy: _auth.currentUid,
        description:
            'Guest check-in: ${entry.guestName} → ${entry.entryZone}',
        metadata: {
          'hostMemberId': entry.hostMemberId,
          'zone': entry.entryZone,
          'fee': entry.entryFee,
          'idProof': AppConstants.aadhaarRedacted, // never log PII
        },
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }

  /// Today's guest entries.
  Stream<List<GuestEntryModel>> watchTodayEntries() {
    final startOfDay = DateTime.now().copyWith(
        hour: 0, minute: 0, second: 0, millisecond: 0);
    return _entries
        .where('checkInAt',
            isGreaterThanOrEqualTo:
                Timestamp.fromDate(startOfDay))
        .orderBy('checkInAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(GuestEntryModel.fromFirestore).toList());
  }

  /// All guest entries for a specific host member.
  Stream<List<GuestEntryModel>> watchMemberGuests(String memberId) =>
      _entries
          .where('hostMemberId', isEqualTo: memberId)
          .orderBy('checkInAt', descending: true)
          .limit(AppConstants.pageSize)
          .snapshots()
          .map((s) => s.docs.map(GuestEntryModel.fromFirestore).toList());
}

// ── Providers ──────────────────────────────────────────────────────────────────

final todayGuestEntriesProvider =
    StreamProvider<List<GuestEntryModel>>((ref) {
  return ref.watch(guestRepositoryProvider).watchTodayEntries();
});

final memberGuestHistoryProvider =
    StreamProvider.family<List<GuestEntryModel>, String>((ref, memberId) {
  return ref.watch(guestRepositoryProvider).watchMemberGuests(memberId);
});

final guestFeeRulesProvider =
    StreamProvider<List<GuestFeeRuleModel>>((ref) {
  return ref.watch(guestRepositoryProvider).watchFeeRules();
});
