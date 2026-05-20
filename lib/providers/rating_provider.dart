/// Rating providers for Namma-Kelsa.
///
/// Requirements: 8.1–8.7
library rating_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/rating.dart';
import '../models/rating_input.dart';
import '../services/rating_service.dart';

/// Singleton [RatingService] provider.
final ratingServiceProvider =
    Provider<RatingService>((ref) => RatingService());

/// All ratings for a worker.
final workerRatingsProvider =
    FutureProvider.family<List<Rating>, String>((ref, workerId) async {
  return ref.read(ratingServiceProvider).getRatingsForWorker(workerId);
});

/// Rating for a specific booking (null if not yet rated).
final bookingRatingProvider =
    FutureProvider.family<Rating?, String>((ref, bookingId) async {
  return ref.read(ratingServiceProvider).getRatingForBooking(bookingId);
});

/// Notifier for submitting a rating.
class RatingNotifier extends StateNotifier<AsyncValue<void>> {
  final RatingService _service;

  RatingNotifier(this._service) : super(const AsyncValue.data(null));

  Future<void> submit(RatingInput input) async {
    state = const AsyncValue.loading();
    try {
      await _service.submitRating(input);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }
}

final ratingNotifierProvider =
    StateNotifierProvider<RatingNotifier, AsyncValue<void>>((ref) {
  return RatingNotifier(ref.read(ratingServiceProvider));
});
