/// Core exception hierarchy for Namma-Kelsa.
///
/// All application-level errors extend [AppException], which is a sealed class
/// so that exhaustive switch/when handling is enforced at compile time.
///
/// Requirements: 1.3, 1.4, 1.6, 2.3, 2.4, 2.7, 2.8, 3.3, 4.4, 5.3, 5.4,
///               5.5, 5.6, 6.7, 6.8, 7.3, 7.6, 8.3, 8.4, 8.7, 12.1, 12.2, 12.6

sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when a network request fails due to no internet connectivity.
///
/// Requirement 12.1: "No internet connection. Please check your network and try again."
class NetworkException extends AppException {
  const NetworkException()
      : super(
            'No internet connection. Please check your network and try again.');
}

/// Thrown when a Supabase API call returns an unexpected server error (HTTP 5xx).
///
/// Requirement 12.2: "Something went wrong. Please try again later."
class ServerException extends AppException {
  const ServerException()
      : super('Something went wrong. Please try again later.');
}

/// Thrown for authentication-related errors such as duplicate email,
/// invalid credentials, or weak passwords.
///
/// Common messages (Requirements 1.3, 1.4, 1.6):
/// - "Email already in use."
/// - "Password must be at least 8 characters."
/// - "Invalid email or password."
/// - "Your session has expired. Please log in again."
class AuthException extends AppException {
  const AuthException(super.message);
}

/// Thrown when user-supplied input fails domain validation rules.
///
/// Common messages (Requirements 2.3, 2.4, 5.4, 5.5, 5.6):
/// - "Please select at least one skill."
/// - "Hourly rate must be between 1 and 99,999 INR."
/// - "Job description is required."
/// - "Preferred date must be today or a future date."
/// - "You already have an active booking with this worker."
class ValidationException extends AppException {
  const ValidationException(super.message);
}

/// Thrown when the [LocationService] cannot obtain GPS coordinates within
/// the 10-second timeout window.
///
/// Requirement 4.4: location could not be determined.
class LocationTimeoutException extends AppException {
  const LocationTimeoutException()
      : super('Location could not be determined. Please enable GPS.');
}

/// Thrown by [StorageService] when an uploaded file fails type or size checks.
///
/// Common messages (Requirements 2.7, 2.8):
/// - "Only JPEG and PNG images are supported."
/// - "Image size must not exceed 5 MB."
class StorageException extends AppException {
  const StorageException(super.message);
}

/// Thrown by [BookingService] when a customer attempts to create a duplicate
/// active booking with the same worker.
///
/// Requirement 5.6: "You already have an active booking with this worker."
class BookingConflictException extends AppException {
  const BookingConflictException(super.message);
}

/// Thrown when a session token has expired and the silent refresh fails.
///
/// Requirement 12.6: "Your session has expired. Please log in again."
class SessionExpiredException extends AppException {
  const SessionExpiredException()
      : super('Your session has expired. Please log in again.');
}
