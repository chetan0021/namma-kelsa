/// App-wide constants for Namma-Kelsa.
///
/// Centralises bucket names, table names, and configuration values
/// referenced across the service and presentation layers.
library;

// ── Supabase Storage ──────────────────────────────────────────────────────────

/// Name of the Supabase Storage bucket used for worker profile photos.
const String kProfilePhotosBucket = 'profile-photos';

// ── Supabase Table Names ──────────────────────────────────────────────────────

/// `profiles` table — stores user role and basic info for every account.
const String kProfilesTable = 'profiles';

/// `worker_profiles` table — stores worker-specific profile data.
const String kWorkerProfilesTable = 'worker_profiles';

/// `bookings` table — stores booking records between customers and workers.
const String kBookingsTable = 'bookings';

/// `ratings` table — stores customer ratings for completed bookings.
const String kRatingsTable = 'ratings';

/// `fcm_tokens` table — stores Firebase Cloud Messaging tokens per user.
const String kFcmTokensTable = 'fcm_tokens';

// ── Search Configuration ──────────────────────────────────────────────────────

/// Maximum search radius in kilometres (Requirement 4.7).
const double kMaxSearchRadiusKm = 50.0;

/// Maximum number of search results returned per query (Requirement 4.9).
const int kMaxSearchResults = 20;

// ── Location ──────────────────────────────────────────────────────────────────

/// Seconds to wait for a GPS fix before throwing [LocationTimeoutException]
/// (Requirement 4.4).
const int kLocationTimeoutSeconds = 10;

// ── UI / UX ───────────────────────────────────────────────────────────────────

/// Minimum duration in milliseconds an async operation must take before a
/// loading indicator is shown (Requirement 12.3).
const int kLoadingThresholdMs = 300;

// ── Rating ────────────────────────────────────────────────────────────────────

/// Number of days after a booking's completion date during which the rating
/// prompt remains visible to the customer (Requirement 8.1).
const int kRatingWindowDays = 30;

// ── Skill Categories ──────────────────────────────────────────────────────────

/// Predefined list of skill category string values that map to
/// [SkillCategory] enum entries.  Used for display, filtering, and
/// database storage.
const List<String> kSkillCategories = [
  'plumber',
  'electrician',
  'carpenter',
  'painter',
  'cleaner',
  'mason',
  'welder',
  'gardener',
];
