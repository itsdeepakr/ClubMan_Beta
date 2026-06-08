import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../auth/providers/auth_provider.dart';
import '../../reports/models/audit_log_model.dart';
import '../models/amenity_models.dart';

final amenityRepositoryProvider = Provider<AmenityRepository>(
    (ref) => AmenityRepository(ref.read(authServiceProvider)));

class AmenityRepository {
  final AuthService _auth;
  final _db = FirebaseFirestore.instance;

  AmenityRepository(this._auth);

  CollectionReference<Map<String, dynamic>> get _amenities =>
      _db.collection(AppConstants.colAmenities);
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection(AppConstants.colAmenityBookings);

  Stream<List<AmenityModel>> watchAmenities() => _amenities
      .where('isActive', isEqualTo: true)
      .snapshots()
      .map((s) => s.docs.map(AmenityModel.fromFirestore).toList());

  Stream<List<AmenityBookingModel>> watchBookingsForDate(DateTime date) {
    final start = date.copyWith(hour: 0, minute: 0, second: 0);
    final end = date.copyWith(hour: 23, minute: 59, second: 59);
    return _bookings
        .where('date',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start),
            isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('date')
        .snapshots()
        .map((s) => s.docs.map(AmenityBookingModel.fromFirestore).toList());
  }

  Stream<List<AmenityBookingModel>> watchMemberBookings(String memberId) =>
      _bookings
          .where('memberId', isEqualTo: memberId)
          .orderBy('date', descending: true)
          .limit(AppConstants.pageSize)
          .snapshots()
          .map((s) => s.docs.map(AmenityBookingModel.fromFirestore).toList());

  Future<void> createBooking(AmenityBookingModel booking) async {
    final batch = _db.batch();
    batch.set(_bookings.doc(), booking.toFirestore());
    batch.set(
      _db.collection(AppConstants.colAuditLogs).doc(),
      AuditLogModel(
        id: '',
        eventType: AppConstants.auditAmenityBook,
        performedBy: _auth.currentUid,
        description:
            '${booking.memberName} booked ${booking.amenityName} (${booking.timeSlot})',
        metadata: {
          'amenityId': booking.amenityId,
          'memberId': booking.memberId,
          'date': booking.date.toIso8601String(),
          'slot': booking.timeSlot,
        },
        timestamp: DateTime.now(),
      ).toFirestore(),
    );
    await batch.commit();
  }

  Future<void> cancelBooking(String bookingId) async {
    await _bookings.doc(bookingId).update({'status': 'Cancelled'});
  }
}

// ── Providers ──────────────────────────────────────────────────────────────────

final amenitiesStreamProvider = StreamProvider<List<AmenityModel>>((ref) {
  return ref.watch(amenityRepositoryProvider).watchAmenities();
});

final bookingsForDateProvider =
    StreamProvider.family<List<AmenityBookingModel>, DateTime>((ref, date) {
  return ref.watch(amenityRepositoryProvider).watchBookingsForDate(date);
});
