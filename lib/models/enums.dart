/// Enumerations for Namma-Kelsa.
///
/// Each enum has:
///   - an extension with `toJson()` → snake_case DB string
///   - a top-level `xFromJson(String)` helper → enum value
///
/// The DB stores snake_case strings, e.g. `in_progress` for
/// [BookingStatus.inProgress].

// ---------------------------------------------------------------------------
// UserRole
// ---------------------------------------------------------------------------

enum UserRole { worker, customer }

extension UserRoleJson on UserRole {
  /// Returns the snake_case string stored in the database.
  String toJson() {
    switch (this) {
      case UserRole.worker:
        return 'worker';
      case UserRole.customer:
        return 'customer';
    }
  }
}

/// Parses a DB snake_case string into a [UserRole].
///
/// Throws [ArgumentError] for unrecognised values.
UserRole userRoleFromJson(String value) {
  switch (value) {
    case 'worker':
      return UserRole.worker;
    case 'customer':
      return UserRole.customer;
    default:
      throw ArgumentError.value(value, 'value', 'Unknown UserRole: $value');
  }
}

// ---------------------------------------------------------------------------
// SkillCategory
// ---------------------------------------------------------------------------

enum SkillCategory {
  plumber,
  electrician,
  carpenter,
  painter,
  cleaner,
  mason,
  welder,
  gardener,
}

extension SkillCategoryJson on SkillCategory {
  /// Returns the snake_case string stored in the database.
  ///
  /// All current values are single words, so the DB value equals the enum
  /// name. The explicit switch keeps this future-proof if multi-word skills
  /// are added later.
  String toJson() {
    switch (this) {
      case SkillCategory.plumber:
        return 'plumber';
      case SkillCategory.electrician:
        return 'electrician';
      case SkillCategory.carpenter:
        return 'carpenter';
      case SkillCategory.painter:
        return 'painter';
      case SkillCategory.cleaner:
        return 'cleaner';
      case SkillCategory.mason:
        return 'mason';
      case SkillCategory.welder:
        return 'welder';
      case SkillCategory.gardener:
        return 'gardener';
    }
  }
}

/// Parses a DB snake_case string into a [SkillCategory].
///
/// Throws [ArgumentError] for unrecognised values.
SkillCategory skillCategoryFromJson(String value) {
  switch (value) {
    case 'plumber':
      return SkillCategory.plumber;
    case 'electrician':
      return SkillCategory.electrician;
    case 'carpenter':
      return SkillCategory.carpenter;
    case 'painter':
      return SkillCategory.painter;
    case 'cleaner':
      return SkillCategory.cleaner;
    case 'mason':
      return SkillCategory.mason;
    case 'welder':
      return SkillCategory.welder;
    case 'gardener':
      return SkillCategory.gardener;
    default:
      throw ArgumentError.value(
          value, 'value', 'Unknown SkillCategory: $value');
  }
}

// ---------------------------------------------------------------------------
// BookingStatus
// ---------------------------------------------------------------------------

enum BookingStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
}

extension BookingStatusJson on BookingStatus {
  /// Returns the snake_case string stored in the database.
  ///
  /// Notable mapping: [BookingStatus.inProgress] → `'in_progress'`.
  String toJson() {
    switch (this) {
      case BookingStatus.pending:
        return 'pending';
      case BookingStatus.accepted:
        return 'accepted';
      case BookingStatus.inProgress:
        return 'in_progress';
      case BookingStatus.completed:
        return 'completed';
      case BookingStatus.cancelled:
        return 'cancelled';
    }
  }
}

/// Parses a DB snake_case string into a [BookingStatus].
///
/// Notable mapping: `'in_progress'` → [BookingStatus.inProgress].
/// Throws [ArgumentError] for unrecognised values.
BookingStatus bookingStatusFromJson(String value) {
  switch (value) {
    case 'pending':
      return BookingStatus.pending;
    case 'accepted':
      return BookingStatus.accepted;
    case 'in_progress':
      return BookingStatus.inProgress;
    case 'completed':
      return BookingStatus.completed;
    case 'cancelled':
      return BookingStatus.cancelled;
    default:
      throw ArgumentError.value(
          value, 'value', 'Unknown BookingStatus: $value');
  }
}
