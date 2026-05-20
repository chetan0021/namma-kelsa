/// Realtime providers for Namma-Kelsa.
///
/// Requirements: 3.4, 6.2, 9.1–9.7
library realtime_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../models/events.dart';
import '../services/realtime_service.dart';

/// Singleton [RealtimeService], disposed with the provider.
final realtimeServiceProvider = Provider<RealtimeService>((ref) {
  final service = RealtimeService(supa.Supabase.instance.client);
  ref.onDispose(service.dispose);
  return service;
});

/// Streams availability events for a list of worker IDs.
final workerAvailabilityStreamProvider =
    StreamProvider.family<WorkerAvailabilityEvent, List<String>>(
        (ref, workerIds) {
  return ref
      .watch(realtimeServiceProvider)
      .subscribeToWorkerAvailability(workerIds);
});

/// Streams booking status events for the current user.
final bookingStatusStreamProvider =
    StreamProvider.family<BookingStatusEvent, String>((ref, userId) {
  return ref
      .watch(realtimeServiceProvider)
      .subscribeToBookingChanges(userId);
});
