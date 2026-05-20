/// Booking request card for the Worker bookings screen.
///
/// Displays customer info, truncated job description, preferred date/time,
/// booking status badge, and contextual action buttons based on status:
///   pending → Accept / Decline
///   accepted → Start
///   in_progress → Finish
///
/// Requirements: 6.1–6.8
library booking_request_card;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/extensions.dart';
import '../../../models/booking.dart';
import '../../../models/enums.dart';
import '../../../providers/booking_provider.dart';
import '../../booking/widgets/booking_status_badge.dart';

class BookingRequestCard extends ConsumerStatefulWidget {
  const BookingRequestCard({required this.booking, super.key});

  final Booking booking;

  @override
  ConsumerState<BookingRequestCard> createState() => _BookingRequestCardState();
}

class _BookingRequestCardState extends ConsumerState<BookingRequestCard> {
  bool _actionLoading = false;

  Future<void> _performAction(BookingStatus newStatus) async {
    setState(() => _actionLoading = true);
    final actorId = Supabase.instance.client.auth.currentUser?.id ?? '';
    try {
      await ref
          .read(bookingActionNotifierProvider.notifier)
          .updateStatus(widget.booking.id, newStatus, actorId);
      // Invalidate the worker bookings list to trigger a refresh.
      ref.invalidate(workerBookingsProvider);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceFirst('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    final theme = Theme.of(context);
    final dateStr =
        DateFormat('dd MMM yyyy').format(booking.preferredDate);
    final timeStr =
        DateFormat('hh:mm a').format(booking.preferredStartTime);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header row: avatar + name + status badge ──────────────────────
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    (booking.customerName ?? '?')[0].toUpperCase(),
                    style: TextStyle(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.customerName ?? 'Customer',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '$dateStr at $timeStr',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                BookingStatusBadge(status: booking.status),
              ],
            ),
            const SizedBox(height: 12),

            // ── Job description ───────────────────────────────────────────────
            Text(
              booking.jobDescription.truncateWithEllipsis(50),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            // ── Action buttons ────────────────────────────────────────────────
            if (_actionLoading)
              const Center(child: CircularProgressIndicator())
            else
              _buildActions(booking.status),
          ],
        ),
      ),
    );
  }

  Widget _buildActions(BookingStatus status) {
    switch (status) {
      case BookingStatus.pending:
        return Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _performAction(BookingStatus.cancelled),
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Decline'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _performAction(BookingStatus.accepted),
                child: const Text('Accept'),
              ),
            ),
          ],
        );
      case BookingStatus.accepted:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _performAction(BookingStatus.inProgress),
            child: const Text('Start Job'),
          ),
        );
      case BookingStatus.inProgress:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _performAction(BookingStatus.completed),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            child: const Text('Mark as Finished'),
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
