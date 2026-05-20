/// Pure validator functions for Namma-Kelsa.
///
/// Each function returns `null` on success or a non-null error string on failure.
/// These are used by form fields and service-layer input validation.
library validators;

// ─── Requirement 1.2 / 1.9 ───────────────────────────────────────────────────

/// Validates an email address.
///
/// Accepts any string that contains an `@` symbol with a non-empty local part
/// and a domain that contains at least one `.` (RFC 5322 simplified check).
/// Returns `null` if valid, otherwise an error string.
String? validateEmail(String email) {
  final trimmed = email.trim();
  if (trimmed.isEmpty) {
    return 'Email is required.';
  }
  // Simplified RFC 5322: local@domain.tld
  final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  if (!emailRegex.hasMatch(trimmed)) {
    return 'Please enter a valid email address.';
  }
  return null;
}

// ─── Requirement 1.4 ─────────────────────────────────────────────────────────

/// Validates a password.
///
/// Password must be at least 8 characters long.
/// Returns `null` if valid, otherwise an error string.
String? validatePassword(String password) {
  if (password.length < 8) {
    return 'Password must be at least 8 characters.';
  }
  return null;
}

// ─── Requirement 1.10 / 2.10 ─────────────────────────────────────────────────

/// Validates a phone number.
///
/// Accepts an optional leading `+` followed by 7–15 digits.
/// Returns `null` if valid, otherwise an error string.
String? validatePhone(String phone) {
  final trimmed = phone.trim();
  if (trimmed.isEmpty) {
    return 'Phone number is required.';
  }
  final phoneRegex = RegExp(r'^\+?[0-9]{7,15}$');
  if (!phoneRegex.hasMatch(trimmed)) {
    return 'Please enter a valid phone number (7–15 digits, optional leading +).';
  }
  return null;
}

// ─── Requirement 1.2 ─────────────────────────────────────────────────────────

/// Validates a full name.
///
/// Must be between 1 and 100 characters (inclusive).
/// Returns `null` if valid, otherwise an error string.
String? validateFullName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) {
    return 'Full name is required.';
  }
  if (trimmed.length > 100) {
    return 'Full name must not exceed 100 characters.';
  }
  return null;
}

// ─── Requirement 2.1 ─────────────────────────────────────────────────────────

/// Validates a worker bio.
///
/// Bio is optional (`null` is accepted). If provided, must be ≤ 500 characters.
/// Returns `null` if valid, otherwise an error string.
String? validateBio(String? bio) {
  if (bio == null) return null;
  if (bio.length > 500) {
    return 'Bio must not exceed 500 characters.';
  }
  return null;
}

// ─── Requirement 2.4 ─────────────────────────────────────────────────────────

/// Validates a worker's hourly rate (in INR).
///
/// Must be between 1 and 99,999 (inclusive).
/// Returns `null` if valid, otherwise an error string.
String? validateHourlyRate(double rate) {
  if (rate < 1 || rate > 99999) {
    return 'Hourly rate must be between 1 and 99,999 INR.';
  }
  return null;
}

// ─── Requirement 5.4 / 5.5 ───────────────────────────────────────────────────

/// Validates a booking job description.
///
/// Must be non-empty and at most 300 characters.
/// Returns `null` if valid, otherwise an error string.
String? validateJobDescription(String desc) {
  if (desc.trim().isEmpty) {
    return 'Job description is required.';
  }
  if (desc.length > 300) {
    return 'Job description must not exceed 300 characters.';
  }
  return null;
}

// ─── Requirement 8.7 ─────────────────────────────────────────────────────────

/// Validates a rating score.
///
/// Must be an integer between 1 and 5 (inclusive).
/// Returns `null` if valid, otherwise an error string.
String? validateRatingScore(int score) {
  if (score < 1 || score > 5) {
    return 'Rating score must be between 1 and 5.';
  }
  return null;
}

// ─── Requirement 8.7 ─────────────────────────────────────────────────────────

/// Validates a review text.
///
/// Review text is optional (`null` is accepted). If provided, must be ≤ 300 characters.
/// Returns `null` if valid, otherwise an error string.
String? validateReviewText(String? text) {
  if (text == null) return null;
  if (text.length > 300) {
    return 'Review text must not exceed 300 characters.';
  }
  return null;
}
