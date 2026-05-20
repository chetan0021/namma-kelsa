import '../models/enums.dart';

// ── BookingStatus extensions ──────────────────────────────────────────────────

/// Valid status transitions per the Booking Status Transition Guard design.
const _validTransitions = {
  BookingStatus.pending: {BookingStatus.accepted, BookingStatus.cancelled},
  BookingStatus.accepted: {BookingStatus.inProgress, BookingStatus.cancelled},
  BookingStatus.inProgress: {BookingStatus.completed},
  BookingStatus.completed: <BookingStatus>{},
  BookingStatus.cancelled: <BookingStatus>{},
};

extension BookingStatusExtension on BookingStatus {
  /// Returns `true` if transitioning from this status to [next] is permitted.
  ///
  /// Valid transitions:
  /// - pending → accepted, cancelled
  /// - accepted → inProgress, cancelled
  /// - inProgress → completed
  /// - completed → (none)
  /// - cancelled → (none)
  bool isValidTransitionTo(BookingStatus next) {
    return _validTransitions[this]?.contains(next) ?? false;
  }
}

// ── String extensions ─────────────────────────────────────────────────────────

extension StringExtension on String {
  /// Returns this string truncated to [maxLength] characters with '...' appended
  /// if the string exceeds [maxLength]. Otherwise returns the string unchanged.
  ///
  /// Requirement 10.2: job description truncated to 50 chars with ellipsis.
  String truncateWithEllipsis(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

// ── DateTime extensions ───────────────────────────────────────────────────────

extension DateTimeExtension on DateTime {
  /// Returns `true` if this [DateTime] falls on the same calendar date as today.
  ///
  /// Requirement 5.5: preferred date must be today or a future date.
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Returns `true` if this [DateTime] is strictly after [DateTime.now()].
  ///
  /// Requirement 5.5: preferred date must be today or a future date.
  bool get isFuture => isAfter(DateTime.now());
}

// ── double extensions ─────────────────────────────────────────────────────────

extension DoubleExtension on double {
  /// Rounds this value to one decimal place.
  ///
  /// Requirements 4.6, 6.3–6.8: distance and rating display rounded to 1 d.p.
  double roundToOneDecimal() {
    return (this * 10).round() / 10;
  }

  /// Rounds this value to two decimal places.
  ///
  /// Requirements 4.6, 8.6: hourly rate and average rating rounded to 2 d.p.
  double roundToTwoDecimal() {
    return (this * 100).round() / 100;
  }
}
