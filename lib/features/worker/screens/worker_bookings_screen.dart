/// Worker bookings screen.
///
/// Shows all bookings for the logged-in worker, sorted by creation date
/// descending, with pull-to-refresh and realtime status updates.
///
/// Requirements: 6.1, 6.2, 9.3, 9.4
library worker_bookings_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../providers/booking_provider.dart';
import '../../../providers/realtime_provider.dart';
import '../../../core/widgets/realtime_status_banner.dart';
import '../widgets/booking_request_card.dart';

class WorkerBookingsScreen extends ConsumerWidget {
  const WorkerBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';

    // Subscribe to realtime booking changes to auto-update the list (Req 9.3).
    ref.watch(bookingStatusStreamProvider(userId));

    final bookingsAsync = ref.watch(workerBookingsProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings'),
      ),
      body: Column(
        children: [
          const RealtimeStatusBanner(),
          Expanded(
            child: bookingsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(e.toString().replaceFirst('Exception: ', '')),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () =>
                            ref.invalidate(workerBookingsProvider(userId)),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (bookings) {
                if (bookings.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inbox_outlined,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No bookings yet',
                            style: TextStyle(
                                fontSize: 18, color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Toggle your availability to start receiving requests.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(workerBookingsProvider(userId)),
                  child: ListView.builder(
                    itemCount: bookings.length,
                    itemBuilder: (context, index) =>
                        BookingRequestCard(booking: bookings[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
