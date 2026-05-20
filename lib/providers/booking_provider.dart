/// Booking providers for Namma-Kelsa.
///
/// Requirements: 5.2–5.6, 6.1–6.8, 7.1–7.6
library booking_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/booking.dart';
import '../models/booking_input.dart';
import '../models/enums.dart';
import '../services/booking_service.dart';

/// Singleton [BookingService] provider.
final bookingServiceProvider =
    Provider<BookingService>((ref) => BookingService());

/// All bookings for a worker, ordered by creation date descending.
final workerBookingsProvider =
    FutureProvider.family<List<Booking>, String>((ref, workerId) async {
  return ref.read(bookingServiceProvider).getBookingsForWorker(workerId);
});

/// All bookings for a customer, ordered by creation date descending.
final customerBookingsProvider =
    FutureProvider.family<List<Booking>, String>((ref, customerId) async {
  return ref.read(bookingServiceProvider).getBookingsForCustomer(customerId);
});

/// A single booking by ID.
final bookingByIdProvider =
    FutureProvider.family<Booking?, String>((ref, bookingId) async {
  return ref.read(bookingServiceProvider).getBookingById(bookingId);
});

/// Notifier for create / update / cancel booking actions.
class BookingActionNotifier extends StateNotifier<AsyncValue<void>> {
  final BookingService _service;

  BookingActionNotifier(this._service) : super(const AsyncValue.data(null));

  Future<Booking?> createBooking(BookingInput input) async {
    state = const AsyncValue.loading();
    try {
      final booking = await _service.createBooking(input);
      state = const AsyncValue.data(null);
      return booking;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }

  Future<void> updateStatus(
      String bookingId, BookingStatus status, String actorId) async {
    state = const AsyncValue.loading();
    try {
      await _service.updateBookingStatus(
        bookingId: bookingId,
        newStatus: status,
        actorId: actorId,
      );
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> cancelBooking(String bookingId, String customerId) async {
    state = const AsyncValue.loading();
    try {
      await _service.cancelBooking(bookingId, customerId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final bookingActionNotifierProvider =
    StateNotifierProvider<BookingActionNotifier, AsyncValue<void>>((ref) {
  return BookingActionNotifier(ref.read(bookingServiceProvider));
});
