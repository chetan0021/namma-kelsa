import 'package:freezed_annotation/freezed_annotation.dart';

part 'rating.freezed.dart';
part 'rating.g.dart';

/// Represents a customer rating submitted for a completed booking.
///
/// [score] is an integer in the range 1–5 (enforced at the DB level).
/// [reviewText] is optional free-text feedback (max 300 chars in DB).
///
/// Field names use [JsonKey] to map Dart camelCase to the snake_case
/// column names stored in the `ratings` table.
@freezed
class Rating with _$Rating {
  const factory Rating({
    required String id,
    @JsonKey(name: 'booking_id') required String bookingId,
    @JsonKey(name: 'worker_id') required String workerId,
    @JsonKey(name: 'customer_id') required String customerId,
    required int score, // 1–5
    @JsonKey(name: 'review_text') String? reviewText,
    @JsonKey(name: 'created_at') required DateTime createdAt,
  }) = _Rating;

  factory Rating.fromJson(Map<String, dynamic> json) => _$RatingFromJson(json);
}
