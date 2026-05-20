import 'package:freezed_annotation/freezed_annotation.dart';
import 'enums.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

// ---------------------------------------------------------------------------
// BookingStatus converter
// ---------------------------------------------------------------------------

/// Maps [BookingStatus] ↔ its snake_case DB string (e.g. `'in_progress'`).
class _BookingStatusConverter implements JsonConverter<BookingStatus, String> {
  const _BookingStatusConverter();

  @override
  BookingStatus fromJson(String json) => bookingStatusFromJson(json);

  @override
  String toJson(BookingStatus status) => status.toJson();
}

// ---------------------------------------------------------------------------
// Date-only converter
// ---------------------------------------------------------------------------

/// Parses a `DATE` column value (e.g. `"2024-01-15"`) into a [DateTime].
///
/// Supabase may return the value as a [String] or already as a [DateTime].
/// On serialisation the date is written back as an ISO-8601 date string.
class _DateOnlyConverter implements JsonConverter<DateTime, Object> {
  const _DateOnlyConverter();

  @override
  DateTime fromJson(Object json) {
    if (json is DateTime) return json;
    // Supabase returns DATE as "YYYY-MM-DD"
    return DateTime.parse(json as String);
  }

  @override
  String toJson(DateTime date) => '${date.year.toString().padLeft(4, '0')}'
      '-${date.month.toString().padLeft(2, '0')}'
      '-${date.day.toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------------------
// Time-of-day converter
// ---------------------------------------------------------------------------

/// Parses a `TIME` column value (e.g. `"09:30:00"`) into a [DateTime].
///
/// The date portion is set to the Unix epoch (1970-01-01) since only the
/// time component is meaningful. Supabase may return the value as a [String]
/// or already as a [DateTime].
class _TimeConverter implements JsonConverter<DateTime, Object> {
  const _TimeConverter();

  @override
  DateTime fromJson(Object json) {
    if (json is DateTime) return json;
    // Supabase returns TIME as "HH:MM:SS" or "HH:MM:SS.ffffff"
    final parts = (json as String).split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final secondParts = parts.length > 2 ? parts[2].split('.') : ['0'];
    final second = int.parse(secondParts[0]);
    return DateTime(1970, 1, 1, hour, minute, second);
  }

  @override
  String toJson(DateTime time) => '${time.hour.toString().padLeft(2, '0')}'
      ':${time.minute.toString().padLeft(2, '0')}'
      ':${time.second.toString().padLeft(2, '0')}';
}

// ---------------------------------------------------------------------------
// Booking model
// ---------------------------------------------------------------------------

@freezed
class Booking with _$Booking {
  const factory Booking({
    required String id,
    @JsonKey(name: 'customer_id') required String customerId,
    @JsonKey(name: 'worker_id') required String workerId,
    @JsonKey(name: 'job_description') required String jobDescription,
    @JsonKey(name: 'preferred_date')
    @_DateOnlyConverter()
    required DateTime preferredDate,
    @JsonKey(name: 'preferred_start_time')
    @_TimeConverter()
    required DateTime preferredStartTime,
    @_BookingStatusConverter() required BookingStatus status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    // Joined fields (populated on fetch, not stored in bookings table)
    @JsonKey(name: 'worker_name') String? workerName,
    @JsonKey(name: 'worker_photo_url') String? workerPhotoUrl,
    @JsonKey(name: 'worker_phone') String? workerPhone,
    @JsonKey(name: 'customer_name') String? customerName,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
}
