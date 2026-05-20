/// Input data for submitting a rating after a completed booking.
///
/// This is a plain input class used to pass data from the UI layer to
/// [RatingService.submitRating].
class RatingInput {
  final String bookingId;
  final String workerId;
  final String customerId;

  /// Rating score from 1 (lowest) to 5 (highest).
  final int score;

  final String? reviewText;

  const RatingInput({
    required this.bookingId,
    required this.workerId,
    required this.customerId,
    required this.score,
    this.reviewText,
  });
}
