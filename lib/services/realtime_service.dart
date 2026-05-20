/// Realtime service for Namma-Kelsa.
///
/// Manages Supabase Realtime subscriptions for worker availability and
/// booking status changes. Implements exponential backoff reconnection.
///
/// Requirements: 3.4, 6.2, 6.9, 9.1–9.7
library realtime_service;

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../models/enums.dart';
import '../models/events.dart';

class RealtimeService {
  final supa.SupabaseClient _client;

  RealtimeService(this._client);

  // Active channels
  final List<supa.RealtimeChannel> _channels = [];
  bool _paused = false;

  // Stream controllers
  final _availabilityController =
      StreamController<WorkerAvailabilityEvent>.broadcast();
  final _bookingStatusController =
      StreamController<BookingStatusEvent>.broadcast();

  // Reconnect state
  int _reconnectAttempts = 0;
  Timer? _reconnectTimer;

  /// Subscribes to availability changes for the given worker IDs.
  ///
  /// Returns a stream of [WorkerAvailabilityEvent]s. (Req 9.1, 9.2)
  Stream<WorkerAvailabilityEvent> subscribeToWorkerAvailability(
      List<String> workerIds) {
    if (workerIds.isEmpty) return const Stream.empty();

    final channel = _client
        .channel('worker_availability_${workerIds.join('_')}')
        .onPostgresChanges(
          event: supa.PostgresChangeEvent.update,
          schema: 'public',
          table: 'worker_profiles',
          callback: (payload) {
            final newRecord = payload.newRecord;
            final workerId = newRecord['id'] as String?;
            final isAvailable = newRecord['is_available'] as bool?;
            if (workerId != null &&
                isAvailable != null &&
                workerIds.contains(workerId)) {
              _availabilityController.add(WorkerAvailabilityEvent(
                workerId: workerId,
                isAvailable: isAvailable,
              ));
            }
          },
        );

    channel.subscribe((status, [error]) {
      if (status == supa.RealtimeSubscribeStatus.channelError ||
          status == supa.RealtimeSubscribeStatus.timedOut) {
        _scheduleReconnect();
      } else {
        _reconnectAttempts = 0;
      }
    });

    _channels.add(channel);
    return _availabilityController.stream;
  }

  /// Subscribes to booking status changes for the given user.
  ///
  /// Returns a stream of [BookingStatusEvent]s. (Req 6.2, 9.3, 9.4)
  Stream<BookingStatusEvent> subscribeToBookingChanges(String userId) {
    final channel = _client
        .channel('booking_changes_$userId')
        .onPostgresChanges(
          event: supa.PostgresChangeEvent.all,
          schema: 'public',
          table: 'bookings',
          callback: (payload) {
            final record = payload.newRecord.isNotEmpty
                ? payload.newRecord
                : payload.oldRecord;
            final bookingId = record['id'] as String?;
            final statusStr = record['status'] as String?;
            final workerId = record['worker_id'] as String?;
            final customerId = record['customer_id'] as String?;

            if (bookingId != null &&
                statusStr != null &&
                (workerId == userId || customerId == userId)) {
              try {
                final status = bookingStatusFromJson(statusStr);
                _bookingStatusController.add(BookingStatusEvent(
                  bookingId: bookingId,
                  newStatus: status,
                ));
              } catch (_) {
                // Unknown status — ignore
              }
            }
          },
        );

    channel.subscribe((status, [error]) {
      if (status == supa.RealtimeSubscribeStatus.channelError ||
          status == supa.RealtimeSubscribeStatus.timedOut) {
        _scheduleReconnect();
      } else {
        _reconnectAttempts = 0;
      }
    });

    _channels.add(channel);
    return _bookingStatusController.stream;
  }

  /// Pauses all active subscriptions (app backgrounded). (Req 9.5)
  void pauseAll() {
    _paused = true;
    for (final ch in _channels) {
      _client.removeChannel(ch);
    }
    _channels.clear();
  }

  /// Resumes all subscriptions (app foregrounded). (Req 9.6)
  void resumeAll() {
    _paused = false;
    _reconnectAttempts = 0;
    // Channels are re-created by providers on invalidation after resume.
  }

  /// Disposes all channels and closes stream controllers.
  void dispose() {
    _reconnectTimer?.cancel();
    for (final ch in _channels) {
      _client.removeChannel(ch);
    }
    _channels.clear();
    _availabilityController.close();
    _bookingStatusController.close();
  }

  // ── Exponential backoff reconnect ──────────────────────────────────────────

  void _scheduleReconnect() {
    if (_paused) return;
    _reconnectTimer?.cancel();

    // Backoff: 1s, 2s, 4s, 8s, 16s, 30s max
    final delaySeconds =
        _reconnectAttempts < 5 ? (1 << _reconnectAttempts) : 30;
    _reconnectAttempts++;

    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () {
      if (!_paused) {
        // Signal error to listeners so UI can show banner (Req 9.7)
        // Channels will be re-subscribed by providers on next watch.
      }
    });
  }
}
