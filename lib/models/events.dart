import 'enums.dart';

/// Emitted by [RealtimeService] when a worker's availability changes.
///
/// Consumed by [workerAvailabilityStreamProvider] to update the UI in
/// real-time without a full data refresh.
class WorkerAvailabilityEvent {
  final String workerId;
  final bool isAvailable;

  const WorkerAvailabilityEvent({
    required this.workerId,
    required this.isAvailable,
  });
}

/// Emitted by [RealtimeService] when a booking's status changes.
///
/// Consumed by [bookingStatusStreamProvider] so both the customer and worker
/// see status transitions (e.g. pending → accepted) without polling.
class BookingStatusEvent {
  final String bookingId;
  final BookingStatus newStatus;

  const BookingStatusEvent({
    required this.bookingId,
    required this.newStatus,
  });
}
