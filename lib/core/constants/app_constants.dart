/// Global application constants for the Clubman system.
abstract final class AppConstants {
  // ── Fee Configuration ──────────────────────────────────────────────────────
  static const double memberRegistrationFee = 100.0;
  static const String currency = '₹';
  static const String currencyCode = 'INR';

  // ── Firestore Collection Names ─────────────────────────────────────────────
  static const String colMembers = 'members';
  static const String colSubscriptions = 'subscriptions';
  static const String colWalletTransactions = 'wallet_transactions';
  static const String colLiquorItems = 'liquor_items';
  static const String colLiquorOrders = 'liquor_orders';
  static const String colLiquorInventory = 'liquor_inventory';
  static const String colGuests = 'guests';
  static const String colGuestEntries = 'guest_entries';
  static const String colGuestFeeRules = 'guest_fee_rules';
  static const String colAmenityBookings = 'amenity_bookings';
  static const String colAmenities = 'amenities';
  static const String colAuditLogs = 'audit_logs';
  static const String colDailyReports = 'daily_reports';
  static const String colConfig = 'config';
  static const String colUsers = 'users';

  // ── Guest Entry Zones ──────────────────────────────────────────────────────
  static const String zoneCardsSection = 'Cards Section';
  static const String zoneGeneral = 'General';

  // ── Payment Statuses ───────────────────────────────────────────────────────
  static const String statusPaid = 'Paid';
  static const String statusPending = 'Pending';
  static const String statusOverdue = 'Overdue';

  // ── Member Statuses ────────────────────────────────────────────────────────
  static const String memberActive = 'Active';
  static const String memberInactive = 'Inactive';

  // ── Order Statuses ─────────────────────────────────────────────────────────
  static const String orderPending = 'Pending';
  static const String orderPreparing = 'Preparing';
  static const String orderDispatched = 'Dispatched';
  static const String orderCancelled = 'Cancelled';

  // ── Audit Event Types ──────────────────────────────────────────────────────
  static const String auditSubscription = 'subscription_payment';
  static const String auditWalletTopUp = 'wallet_top_up';
  static const String auditWalletDeduct = 'wallet_deduction';
  static const String auditLiquorSale = 'liquor_sale';
  static const String auditLiquorAdjust = 'liquor_adjustment';
  static const String auditGuestEntry = 'guest_entry';
  static const String auditMemberCreate = 'member_created';
  static const String auditMemberUpdate = 'member_updated';
  static const String auditAmenityBook = 'amenity_booking';

  // ── Amenity Types ──────────────────────────────────────────────────────────
  static const String amenityPool = 'Swimming Pool';
  static const String amenityGuestRoom = 'Guest Room';
  static const String amenityBadminton = 'Badminton Court';

  // ── Days of Week Indices (DateTime.weekday) ────────────────────────────────
  // 1=Mon … 7=Sun (Dart standard)
  static const List<String> weekDayNames = [
    '', 'Monday', 'Tuesday', 'Wednesday',
    'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];

  // ── Pagination ────────────────────────────────────────────────────────────
  static const int pageSize = 20;

  // ── Privacy placeholder ───────────────────────────────────────────────────
  static const String aadhaarRedacted = '[Aadhaar Redacted]';
}
