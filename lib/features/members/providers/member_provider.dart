import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/constants/app_constants.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../../reports/models/audit_log_model.dart';
import '../models/member_model.dart';

final memberRepositoryProvider = Provider<MemberRepository>(
    (ref) => MemberRepository(ref.read(authServiceProvider)));

class MemberRepository {
  final AuthService _auth;
  final _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  MemberRepository(this._auth);

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection(AppConstants.colMembers);

  /// Real-time stream of all members, ordered by name.
  Stream<List<MemberModel>> watchMembers() => _col
      .orderBy('fullName')
      .snapshots()
      .map((s) => s.docs.map(MemberModel.fromFirestore).toList());

  /// Real-time stream of a single member.
  Stream<MemberModel?> watchMember(String id) => _col
      .doc(id)
      .snapshots()
      .map((d) => d.exists ? MemberModel.fromFirestore(d) : null);

  Future<MemberModel> getMember(String id) async {
    final doc = await _col.doc(id).get();
    return MemberModel.fromFirestore(doc);
  }

  Future<void> createMember(MemberModel member) async {
    final batch = _db.batch();
    final docRef = _col.doc();
    batch.set(docRef, member.toFirestore());
    // Immutable audit log
    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditMemberCreate,
        performedBy: _auth.currentUid,
        description: 'Member registered: ${member.fullName}',
        metadata: {'memberId': member.memberId, 'name': member.fullName},
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }

  Future<void> updateMember(String docId, MemberModel updated) async {
    final batch = _db.batch();
    batch.update(_col.doc(docId), {
      ...updated.toFirestore(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditMemberUpdate,
        performedBy: _auth.currentUid,
        description: 'Member updated: ${updated.fullName}',
        metadata: {'docId': docId},
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }

  /// Generate a unique member ID string.
  String generateMemberId() => 'CM-${_uuid.v4().substring(0, 6).toUpperCase()}';
}

// ── Providers ──────────────────────────────────────────────────────────────────

final membersStreamProvider = StreamProvider<List<MemberModel>>((ref) {
  return ref.watch(memberRepositoryProvider).watchMembers();
});

final memberDetailProvider =
    StreamProvider.family<MemberModel?, String>((ref, id) {
  return ref.watch(memberRepositoryProvider).watchMember(id);
});
