/// Booking detail screen — shows full booking information.
///
/// - Worker info (name, photo)
/// - Job description, preferred date/time
/// - Large [BookingStatusBadge]
/// - Worker phone (only when status == accepted) (Req 7.4)
/// - Cancel button for customer when status == pending (Req 7.5)
/// - [RatingPromptCard] for customer when booking is completed (Req 8.1)
///
/// Requirements: 5.1, 7.4, 7.5, 7.6, 8.1
library booking_detail_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/enums.dart';
import '../../../providers/booking_provider.dart';
import '../../../providers/rating_provider.dart';
import '../widgets/booking_status_badge.dart';
import '../widgets/rating_prompt_card.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingAsync = ref.watch(bookingByIdProvider(bookingId));
    final currentUserId =
        Supabase.instance.client.auth.currentUser?.id ?? '';
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      body: bookingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
        data: (booking) {
          if (booking == null) {
            return const Center(child: Text('Booking not found.'));
          }
          final isCustomer = booking.customerId == currentUserId;
          final dateStr =
              DateFormat('dd MMM yyyy').format(booking.preferredDate);
          final timeStr =
              DateFormat('hh:mm a').format(booking.preferredStartTime);

          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(bookingByIdProvider(bookingId)),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Status badge ───────────────────────────────────────────
                  Center(child: BookingStatusBadge(status: booking.status)),
                  const SizedBox(height: 24),

                  // ── Worker info ────────────────────────────────────────────
                  if (isCustomer) ...[
                    _infoCard(
                      context,
                      icon: Icons.person_outline,
                      title: 'Worker',
                      value: booking.workerName ?? 'Unknown',
                    ),
                    if (booking.status == BookingStatus.accepted &&
                        booking.workerPhone != null)
                      _infoCard(
                        context,
                        icon: Icons.phone_outlined,
                        title: 'Worker Phone',
                        value: booking.workerPhone!,
                      ),
                  ] else ...[
                    _infoCard(
                      context,
                      icon: Icons.person_outline,
                      title: 'Customer',
                      value: booking.customerName ?? 'Unknown',
                    ),
                  ],

                  // ── Job details ────────────────────────────────────────────
                  _infoCard(
                    context,
                    icon: Icons.work_outline,
                    title: 'Job Description',
                    value: booking.jobDescription,
                  ),
                  _infoCard(
                    context,
                    icon: Icons.calendar_today_outlined,
                    title: 'Preferred Date',
                    value: dateStr,
                  ),
                  _infoCard(
                    context,
                    icon: Icons.access_time_outlined,
                    title: 'Preferred Time',
                    value: timeStr,
                  ),

                  const SizedBox(height: 16),

                  // ── Cancel button (customer, pending only) ─────────────────
                  if (isCustomer &&
                      booking.status == BookingStatus.pending) ...[
                    OutlinedButton.icon(
                      icon: const Icon(Icons.cancel_outlined,
                          color: Colors.red),
                      label: const Text('Cancel Booking',
                          style: TextStyle(color: Colors.red)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red),
                      ),
                      onPressed: () =>
                          _cancelBooking(context, ref, booking.id, currentUserId),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // ── Rating prompt (customer, completed bookings) ────────────
                  if (isCustomer) ...[
                    RatingPromptCard(booking: booking),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _cancelBooking(BuildContext context, WidgetRef ref,
      String bookingId, String customerId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content:
            const Text('Are you sure you want to cancel this booking?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('No')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Yes, Cancel')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await ref
          .read(bookingActionNotifierProvider.notifier)
          .cancelBooking(bookingId, customerId);
      ref.invalidate(bookingByIdProvider(bookingId));
      ref.invalidate(customerBookingsProvider(customerId));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking cancelled.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _infoCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          )),
                  const SizedBox(height: 2),
                  Text(value,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
