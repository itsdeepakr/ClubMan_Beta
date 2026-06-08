import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/common_widgets.dart';
import '../models/amenity_models.dart';
import '../providers/amenity_provider.dart';

class AmenitiesScreen extends ConsumerStatefulWidget {
  const AmenitiesScreen({super.key});

  @override
  ConsumerState<AmenitiesScreen> createState() => _AmenitiesScreenState();
}

class _AmenitiesScreenState extends ConsumerState<AmenitiesScreen> {
  DateTime _selectedDay = DateTime.now();
  AmenityModel? _selectedAmenity;

  // Default time slots
  static const _slots = [
    '06:00 - 07:00', '07:00 - 08:00', '08:00 - 09:00',
    '09:00 - 10:00', '10:00 - 11:00', '11:00 - 12:00',
    '16:00 - 17:00', '17:00 - 18:00', '18:00 - 19:00',
    '19:00 - 20:00', '20:00 - 21:00',
  ];

  @override
  Widget build(BuildContext context) {
    final amenitiesAsync = ref.watch(amenitiesStreamProvider);
    final bookingsAsync = ref.watch(bookingsForDateProvider(_selectedDay));

    return Scaffold(
      backgroundColor: AppColors.backgroundIvory,
      appBar: AppBar(title: const Text('Amenities & Bookings')),
      body: amenitiesAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryRed)),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (amenities) {
          if (amenities.isEmpty) {
            return EmptyStateView(
              icon: Icons.pool_outlined,
              title: 'No amenities configured',
              subtitle: 'Amenities are seeded via Firebase console.',
              action: _seedHint(),
            );
          }
          _selectedAmenity ??= amenities.first;
          return Column(
            children: [
              // ── Amenity selector ─────────────────────────────────────────
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: amenities
                      .map(
                        (a) => Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: _AmenityChip(
                            amenity: a,
                            selected: _selectedAmenity?.id == a.id,
                            onTap: () =>
                                setState(() => _selectedAmenity = a),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),

              // ── Calendar ─────────────────────────────────────────────────
              TableCalendar(
                firstDay: DateTime.now().subtract(const Duration(days: 30)),
                lastDay: DateTime.now().add(const Duration(days: 90)),
                focusedDay: _selectedDay,
                selectedDayPredicate: (d) => isSameDay(d, _selectedDay),
                onDaySelected: (selected, _) =>
                    setState(() => _selectedDay = selected),
                calendarStyle: const CalendarStyle(
                  selectedDecoration: BoxDecoration(
                    color: AppColors.primaryRed,
                    shape: BoxShape.circle,
                  ),
                  todayDecoration: BoxDecoration(
                    color: AppColors.primaryRedLight,
                    shape: BoxShape.circle,
                  ),
                  todayTextStyle: TextStyle(color: AppColors.primaryRed),
                  weekendTextStyle: TextStyle(color: AppColors.error),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                  titleTextStyle: AppTextStyles.headlineSmall,
                ),
              ),

              const Divider(height: 1),

              // ── Slots for selected day ────────────────────────────────────
              Expanded(
                child: bookingsAsync.when(
                  loading: () => const Center(
                      child: CircularProgressIndicator(
                          color: AppColors.primaryRed)),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (bookings) {
                    final amenityBookings = bookings
                        .where((b) =>
                            b.amenityId == _selectedAmenity?.id)
                        .toList();

                    return ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Row(
                          children: [
                            Text(
                              '${_selectedAmenity?.name ?? ''} – ${DateFormat('d MMM').format(_selectedDay)}',
                              style: AppTextStyles.headlineSmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ..._slots.map((slot) {
                          final existing = amenityBookings
                              .where((b) => b.timeSlot == slot)
                              .toList();
                          final isBooked = existing.isNotEmpty &&
                              existing.first.status == 'Confirmed';
                          return _SlotRow(
                            slot: slot,
                            isBooked: isBooked,
                            booking:
                                isBooked ? existing.first : null,
                            onBook: () =>
                                _showBookingDialog(slot),
                            onCancel: isBooked
                                ? () =>
                                    ref
                                        .read(amenityRepositoryProvider)
                                        .cancelBooking(existing.first.id)
                                : null,
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _seedHint() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.highlightBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Seed amenities in Firestore:\n• Swimming Pool\n• Badminton Court\n• Guest Room',
        style: AppTextStyles.bodySmall,
      ),
    );
  }

  Future<void> _showBookingDialog(String slot) async {
    final nameCtrl = TextEditingController();
    final memberIdCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Book ${_selectedAmenity?.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Slot: $slot',
                style: AppTextStyles.bodyMedium
                    .copyWith(color: AppColors.primaryRed)),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Member Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: memberIdCtrl,
              decoration:
                  const InputDecoration(labelText: 'Member ID (optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Book'),
          ),
        ],
      ),
    );

    if (confirmed == true &&
        nameCtrl.text.isNotEmpty &&
        _selectedAmenity != null) {
      final booking = AmenityBookingModel(
        id: '',
        amenityId: _selectedAmenity!.id,
        amenityName: _selectedAmenity!.name,
        memberId: memberIdCtrl.text.trim(),
        memberName: nameCtrl.text.trim(),
        date: _selectedDay,
        timeSlot: slot,
        status: 'Confirmed',
        bookedAt: DateTime.now(),
      );
      await ref.read(amenityRepositoryProvider).createBooking(booking);
    }
  }
}

class _AmenityChip extends StatelessWidget {
  final AmenityModel amenity;
  final bool selected;
  final VoidCallback onTap;
  const _AmenityChip(
      {required this.amenity,
      required this.selected,
      required this.onTap});

  IconData _icon() {
    if (amenity.name.contains('Pool')) return Icons.pool_outlined;
    if (amenity.name.contains('Badminton')) return Icons.sports_tennis_outlined;
    if (amenity.name.contains('Room')) return Icons.hotel_outlined;
    return Icons.star_outline;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryRed : AppColors.cardSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color:
                  selected ? AppColors.primaryRed : AppColors.border),
        ),
        child: Row(
          children: [
            Icon(_icon(),
                color: selected
                    ? AppColors.cardSurface
                    : AppColors.textSecondary,
                size: 18),
            const SizedBox(width: 8),
            Text(amenity.name,
                style: AppTextStyles.labelMedium.copyWith(
                    color: selected
                        ? AppColors.cardSurface
                        : AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}

class _SlotRow extends StatelessWidget {
  final String slot;
  final bool isBooked;
  final AmenityBookingModel? booking;
  final VoidCallback onBook;
  final VoidCallback? onCancel;

  const _SlotRow({
    required this.slot,
    required this.isBooked,
    this.booking,
    required this.onBook,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isBooked
            ? AppColors.errorLight
            : AppColors.cardSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: isBooked
                ? AppColors.error.withOpacity(0.3)
                : AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            isBooked ? Icons.block_outlined : Icons.circle_outlined,
            size: 16,
            color:
                isBooked ? AppColors.error : AppColors.success,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(slot, style: AppTextStyles.labelLarge),
                if (isBooked && booking != null)
                  Text(booking!.memberName,
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.error)),
              ],
            ),
          ),
          if (!isBooked)
            TextButton(onPressed: onBook, child: const Text('Book'))
          else
            TextButton(
              onPressed: onCancel,
              style: TextButton.styleFrom(
                  foregroundColor: AppColors.error),
              child: const Text('Cancel'),
            ),
        ],
      ),
    );
  }
}
