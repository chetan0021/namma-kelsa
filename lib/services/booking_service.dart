/// Booking service for Namma-Kelsa.
///
/// Handles creating bookings, updating status, and fetching booking lists.
///
/// Requirements: 5.2–5.6, 6.3–6.8, 7.5, 7.6
library booking_service;

import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../core/extensions.dart';
import '../core/validators.dart';
import '../models/booking.dart';
import '../models/booking_input.dart';
import '../models/enums.dart';

class BookingService {
  supa.SupabaseClient get _client => supa.Supabase.instance.client;

  /// Creates a new booking with status `pending`.
  ///
  /// Validates job description and preferred date, checks for duplicate
  /// active bookings, then inserts into `bookings`.
  ///
  /// Throws:
  /// - [ValidationException] for invalid inputs (Req 5.4, 5.5)
  /// - [BookingConflictException] for duplicate active booking (Req 5.6)
  Future<Booking> createBooking(BookingInput input) async {
    // Validate job description
    final descError = validateJobDescription(input.jobDescription);
    if (descError != null) throw ValidationException(descError);

    // Validate preferred date is today or future (Req 5.5)
    final date = input.preferredDate;
    if (!date.isToday && !date.isFuture) {
      throw const ValidationException(
          'Preferred date must be today or a future date.');
    }

    // Check for existing active booking (Req 5.6)
    try {
      final existing = await _client
          .from(kBookingsTable)
          .select('id')
          .eq('customer_id', input.customerId)
          .eq('worker_id', input.workerId)
          .inFilter('status', ['pending', 'accepted']).limit(1);

      if ((existing as List).isNotEmpty) {
        throw const BookingConflictException(
            'You already have an active booking with this worker.');
      }
    } on BookingConflictException {
      rethrow;
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
    }

    // Insert booking
    try {
      final response = await _client
          .from(kBookingsTable)
          .insert({
            'customer_id': input.customerId,
            'worker_id': input.workerId,
            'job_description': input.jobDescription.trim(),
            'preferred_date': _formatDate(input.preferredDate),
            'preferred_start_time': _formatTime(input.preferredStartTime),
            'status': BookingStatus.pending.toJson(),
          })
          .select()
          .single();

      return Booking.fromJson(response);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Updates a booking's status after validating the transition.
  ///
  /// Throws:
  /// - [ValidationException] for invalid transitions (Req 6.8)
  /// - [ValidationException] if worker already has in_progress booking (Req 6.7)
  Future<Booking> updateBookingStatus({
    required String bookingId,
    required BookingStatus newStatus,
    required String actorId,
  }) async {
    // Fetch current booking
    final current = await getBookingById(bookingId);
    if (current == null) {
      throw const ValidationException('Booking not found.');
    }

    // Validate transition (Req 6.8)
    if (!current.status.isValidTransitionTo(newStatus)) {
      throw ValidationException(
          'Cannot transition from ${current.status.toJson()} to ${newStatus.toJson()}.');
    }

    // If accepting, check worker has no in_progress booking (Req 6.7)
    if (newStatus == BookingStatus.accepted) {
      final inProgress = await _client
          .from(kBookingsTable)
          .select('id')
          .eq('worker_id', actorId)
          .eq('status', BookingStatus.inProgress.toJson())
          .limit(1);

      if ((inProgress as List).isNotEmpty) {
        throw const ValidationException(
            'You already have an active job in progress.');
      }
    }

    try {
      final response = await _client
          .from(kBookingsTable)
          .update({
            'status': newStatus.toJson(),
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', bookingId)
          .select()
          .single();

      return Booking.fromJson(response);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Returns all bookings for a worker, ordered by creation date descending.
  Future<List<Booking>> getBookingsForWorker(String workerId) async {
    try {
      final response = await _client
          .from(kBookingsTable)
          .select()
          .eq('worker_id', workerId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((row) => Booking.fromJson(row as Map<String, dynamic>))
          .toList();
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Returns all bookings for a customer, ordered by creation date descending.
  Future<List<Booking>> getBookingsForCustomer(String customerId) async {
    try {
      final response = await _client
          .from(kBookingsTable)
          .select()
          .eq('customer_id', customerId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((row) => Booking.fromJson(row as Map<String, dynamic>))
          .toList();
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Fetches a single booking by ID. Returns `null` if not found.
  Future<Booking?> getBookingById(String bookingId) async {
    try {
      final response = await _client
          .from(kBookingsTable)
          .select()
          .eq('id', bookingId)
          .maybeSingle();

      if (response == null) return null;
      return Booking.fromJson(response);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Cancels a pending booking (customer action). Req 7.5, 7.6.
  Future<void> cancelBooking(String bookingId, String customerId) async {
    final booking = await getBookingById(bookingId);
    if (booking == null) {
      throw const ValidationException('Booking not found.');
    }

    if (booking.status == BookingStatus.inProgress ||
        booking.status == BookingStatus.completed) {
      throw ValidationException(
          'Cannot cancel a booking with status ${booking.status.toJson()}.');
    }

    await updateBookingStatus(
      bookingId: bookingId,
      newStatus: BookingStatus.cancelled,
      actorId: customerId,
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String _formatTime(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:'
      '${t.minute.toString().padLeft(2, '0')}:'
      '${t.second.toString().padLeft(2, '0')}';

  Never _rethrowPostgrest(supa.PostgrestException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('network') || msg.contains('connection')) {
      throw const NetworkException();
    }
    throw const ServerException();
  }

  void _rethrowNetworkOrServer(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('socketexception') ||
        msg.contains('network') ||
        msg.contains('failed host lookup')) {
      throw const NetworkException();
    }
    throw const ServerException();
  }
}
