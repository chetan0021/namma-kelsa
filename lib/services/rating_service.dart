/// Rating service for Namma-Kelsa.
///
/// Handles submitting and fetching ratings for completed bookings.
///
/// Requirements: 8.2–8.7
library rating_service;

import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../core/validators.dart';
import '../models/enums.dart';
import '../models/rating.dart';
import '../models/rating_input.dart';

class RatingService {
  supa.SupabaseClient get _client => supa.Supabase.instance.client;

  /// Submits a rating for a completed booking.
  ///
  /// Validates score and review text, checks booking is completed and not
  /// already rated, then inserts into `ratings`.
  ///
  /// Throws [ValidationException] for invalid inputs or wrong booking state.
  Future<Rating> submitRating(RatingInput input) async {
    // Validate score (Req 8.7)
    final scoreError = validateRatingScore(input.score);
    if (scoreError != null) throw ValidationException(scoreError);

    // Validate review text (Req 8.7)
    if (input.reviewText != null) {
      final reviewError = validateReviewText(input.reviewText);
      if (reviewError != null) throw ValidationException(reviewError);
    }

    // Check booking is completed (Req 8.4)
    try {
      final booking = await _client
          .from(kBookingsTable)
          .select('status')
          .eq('id', input.bookingId)
          .single();

      final status = booking['status'] as String;
      if (status != BookingStatus.completed.toJson()) {
        throw const ValidationException(
            'Ratings can only be submitted for completed bookings.');
      }
    } on ValidationException {
      rethrow;
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
    }

    // Check no existing rating for this booking (Req 8.3)
    try {
      final existing = await _client
          .from(kRatingsTable)
          .select('id')
          .eq('booking_id', input.bookingId)
          .limit(1);

      if ((existing as List).isNotEmpty) {
        throw const ValidationException(
            'A rating has already been submitted for this booking.');
      }
    } on ValidationException {
      rethrow;
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
    }

    // Insert rating
    try {
      final response = await _client
          .from(kRatingsTable)
          .insert({
            'booking_id': input.bookingId,
            'worker_id': input.workerId,
            'customer_id': input.customerId,
            'score': input.score,
            'review_text': input.reviewText,
          })
          .select()
          .single();

      return Rating.fromJson(response);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Returns all ratings for a worker, ordered by creation date descending.
  Future<List<Rating>> getRatingsForWorker(String workerId) async {
    try {
      final response = await _client
          .from(kRatingsTable)
          .select()
          .eq('worker_id', workerId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((row) => Rating.fromJson(row as Map<String, dynamic>))
          .toList();
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Returns the rating for a specific booking, or `null` if not yet rated.
  Future<Rating?> getRatingForBooking(String bookingId) async {
    try {
      final response = await _client
          .from(kRatingsTable)
          .select()
          .eq('booking_id', bookingId)
          .maybeSingle();

      if (response == null) return null;
      return Rating.fromJson(response);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  // ── Error helpers ──────────────────────────────────────────────────────────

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
