# Design Document — Namma-Kelsa

## Overview

Namma-Kelsa is an Android Flutter labor-marketplace app that connects daily-wage workers with customers. Workers toggle availability and receive booking requests; customers search by skill and GPS proximity, book workers, and submit ratings. The backend is Supabase (PostgreSQL + PostGIS + Auth + Storage + Realtime). Push notifications are delivered via Firebase Cloud Messaging (FCM). State management uses Riverpod; navigation uses GoRouter.

### Key Design Decisions

| Decision | Choice | Rationale |
|---|---|---|
| State management | Riverpod (flutter_riverpod + riverpod_annotation) | Code-gen providers, compile-safe, testable |
| Navigation | GoRouter with StatefulShellRoute | Stateful bottom-nav tabs, deep-link support |
| Backend | Supabase (PostgreSQL + PostGIS) | Auth, DB, Storage, Realtime in one SDK |
| Geo queries | PostGIS `ST_DWithin` + `ST_Distance` via RPC | Server-side distance filtering, GIST index |
| Push notifications | Firebase Cloud Messaging (FCM) | Android-native, reliable delivery |
| Image upload | Supabase Storage | Integrated with auth, public CDN URLs |
| Realtime | Supabase Realtime Postgres Changes | WebSocket channel per table/filter |


---

## Architecture

### System Component Diagram

```mermaid
graph TD
    subgraph Android Device
        UI[Flutter UI Layer<br/>Screens / Widgets]
        Providers[Riverpod Providers<br/>State Layer]
        Services[Service Layer<br/>Auth / Worker / Booking / Rating / Search / Realtime / Storage / Location / Notification]
        Router[GoRouter]
    end

    subgraph Supabase Cloud
        SupaAuth[Supabase Auth<br/>JWT sessions]
        SupaDB[(PostgreSQL + PostGIS<br/>profiles / bookings / ratings)]
        SupaStorage[Supabase Storage<br/>profile-photos bucket]
        SupaRealtime[Supabase Realtime<br/>WebSocket channels]
    end

    subgraph Firebase
        FCM[Firebase Cloud Messaging]
        SupaEdge[Supabase Edge Function<br/>send-notification]
    end

    UI --> Router
    UI --> Providers
    Providers --> Services
    Services --> SupaAuth
    Services --> SupaDB
    Services --> SupaStorage
    Services --> SupaRealtime
    SupaDB -->|DB trigger| SupaEdge
    SupaEdge --> FCM
    FCM --> Android Device
```

### Layered Architecture

```
┌─────────────────────────────────────────────┐
│  Presentation Layer  (lib/features/*/screens)│
│  Widgets, Screens, GoRouter shell            │
├─────────────────────────────────────────────┤
│  State Layer  (lib/features/*/providers)     │
│  Riverpod AsyncNotifiers / StateNotifiers    │
├─────────────────────────────────────────────┤
│  Service Layer  (lib/services/)              │
│  AuthService, WorkerService, BookingService, │
│  RatingService, SearchService, RealtimeService│
│  StorageService, LocationService, NotifService│
├─────────────────────────────────────────────┤
│  Data / Model Layer  (lib/models/)           │
│  Dart data classes, JSON serialization       │
├─────────────────────────────────────────────┤
│  Infrastructure  (lib/core/)                 │
│  Supabase client, FCM init, error handling   │
└─────────────────────────────────────────────┘
```


---

## Components and Interfaces

### Service Layer — Method Signatures

#### AuthService (`lib/services/auth_service.dart`)

```dart
class AuthService {
  Future<AuthResult> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required UserRole role,
  });

  Future<AuthResult> login({
    required String email,
    required String password,
  });

  Future<void> logout();

  Future<Session?> restoreSession();

  Future<void> refreshSession();

  Stream<AuthState> get authStateChanges;

  User? get currentUser;
  String? get currentUserId;
}
```

#### WorkerService (`lib/services/worker_service.dart`)

```dart
class WorkerService {
  Future<WorkerProfile> createOrUpdateProfile(WorkerProfileInput input);

  Future<WorkerProfile?> getProfile(String workerId);

  Future<void> toggleAvailability(String workerId, bool isAvailable);

  Future<List<WorkerProfile>> getWorkersByIds(List<String> ids);
}
```

#### SearchService (`lib/services/search_service.dart`)

```dart
class SearchService {
  /// Calls PostGIS RPC `search_workers_nearby`.
  /// Returns up to 20 workers ordered by ascending distance.
  Future<List<WorkerSearchResult>> searchWorkers({
    required SkillCategory skill,
    required double latitude,
    required double longitude,
    double radiusKm = 50.0,
    int limit = 20,
  });
}
```

#### BookingService (`lib/services/booking_service.dart`)

```dart
class BookingService {
  Future<Booking> createBooking(BookingInput input);

  Future<Booking> updateBookingStatus({
    required String bookingId,
    required BookingStatus newStatus,
    required String actorId,
  });

  Future<List<Booking>> getBookingsForWorker(String workerId);

  Future<List<Booking>> getBookingsForCustomer(String customerId);

  Future<Booking?> getBookingById(String bookingId);

  Future<void> cancelBooking(String bookingId, String customerId);
}
```

#### RatingService (`lib/services/rating_service.dart`)

```dart
class RatingService {
  Future<Rating> submitRating(RatingInput input);

  Future<List<Rating>> getRatingsForWorker(String workerId);

  Future<Rating?> getRatingForBooking(String bookingId);
}
```

#### StorageService (`lib/services/storage_service.dart`)

```dart
class StorageService {
  /// Validates type (JPEG/PNG) and size (≤5 MB) before upload.
  Future<String> uploadProfilePhoto({
    required String userId,
    required File imageFile,
  });
}
```

#### LocationService (`lib/services/location_service.dart`)

```dart
class LocationService {
  /// Resolves within 10 s or throws LocationTimeoutException.
  Future<LatLng> getCurrentLocation();
}
```

#### RealtimeService (`lib/services/realtime_service.dart`)

```dart
class RealtimeService {
  Stream<WorkerAvailabilityEvent> subscribeToWorkerAvailability(
      List<String> workerIds);

  Stream<BookingStatusEvent> subscribeToBookingChanges(String userId);

  void pauseAll();

  void resumeAll();

  void dispose();
}
```

#### NotificationService (`lib/services/notification_service.dart`)

```dart
class NotificationService {
  Future<void> initialize();

  Future<void> requestPermission();

  Future<String?> getFcmToken();

  Future<void> saveFcmToken(String userId, String token);

  Stream<RemoteMessage> get onForegroundMessage;

  Future<void> handleBackgroundMessage(RemoteMessage message);
}
```


---

## Data Models

### Enumerations

```dart
// lib/models/enums.dart

enum UserRole { worker, customer }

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

enum BookingStatus {
  pending,
  accepted,
  inProgress,
  completed,
  cancelled,
}
```

### Core Dart Models

```dart
// lib/models/user_profile.dart
@freezed
class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String id,           // = auth.uid
    required String fullName,
    required String email,
    required String phone,
    required UserRole role,
    required DateTime createdAt,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
```

```dart
// lib/models/worker_profile.dart
@freezed
class WorkerProfile with _$WorkerProfile {
  const factory WorkerProfile({
    required String id,           // = auth.uid
    required String fullName,
    required String phone,
    String? photoUrl,
    String? bio,
    required List<SkillCategory> skills,
    required double hourlyRate,
    required String city,
    required bool isAvailable,
    required double averageRating,
    required int completedBookingsCount,
    double? latitude,
    double? longitude,
    required DateTime updatedAt,
  }) = _WorkerProfile;

  factory WorkerProfile.fromJson(Map<String, dynamic> json) =>
      _$WorkerProfileFromJson(json);
}
```

```dart
// lib/models/worker_search_result.dart
@freezed
class WorkerSearchResult with _$WorkerSearchResult {
  const factory WorkerSearchResult({
    required String workerId,
    required String fullName,
    String? photoUrl,
    required List<SkillCategory> skills,
    required double averageRating,
    required double hourlyRate,
    required double distanceKm,
  }) = _WorkerSearchResult;

  factory WorkerSearchResult.fromJson(Map<String, dynamic> json) =>
      _$WorkerSearchResultFromJson(json);
}
```

```dart
// lib/models/booking.dart
@freezed
class Booking with _$Booking {
  const factory Booking({
    required String id,
    required String customerId,
    required String workerId,
    required String jobDescription,
    required DateTime preferredDate,
    required DateTime preferredStartTime,
    required BookingStatus status,
    required DateTime createdAt,
    DateTime? updatedAt,
    // Joined fields (populated on fetch)
    String? workerName,
    String? workerPhotoUrl,
    String? workerPhone,
    String? customerName,
  }) = _Booking;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);
}
```

```dart
// lib/models/rating.dart
@freezed
class Rating with _$Rating {
  const factory Rating({
    required String id,
    required String bookingId,
    required String workerId,
    required String customerId,
    required int score,           // 1–5
    String? reviewText,
    required DateTime createdAt,
  }) = _Rating;

  factory Rating.fromJson(Map<String, dynamic> json) =>
      _$RatingFromJson(json);
}
```

```dart
// lib/models/worker_profile_input.dart
class WorkerProfileInput {
  final String fullName;
  final String phone;
  final File? photoFile;
  final String? bio;
  final List<SkillCategory> skills;
  final double hourlyRate;
  final String city;
  final double? latitude;
  final double? longitude;
}

// lib/models/booking_input.dart
class BookingInput {
  final String customerId;
  final String workerId;
  final String jobDescription;
  final DateTime preferredDate;
  final DateTime preferredStartTime;
}

// lib/models/rating_input.dart
class RatingInput {
  final String bookingId;
  final String workerId;
  final String customerId;
  final int score;
  final String? reviewText;
}
```

```dart
// lib/models/events.dart
class WorkerAvailabilityEvent {
  final String workerId;
  final bool isAvailable;
}

class BookingStatusEvent {
  final String bookingId;
  final BookingStatus newStatus;
}
```


---

## Database Schema

All tables live in the `public` schema. PostGIS extension is enabled. Row Level Security (RLS) is enabled on every table.

### Tables

#### `profiles`

```sql
CREATE TABLE public.profiles (
  id          UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name   TEXT NOT NULL CHECK (char_length(full_name) BETWEEN 1 AND 100),
  email       TEXT NOT NULL,
  phone       TEXT NOT NULL CHECK (phone ~ '^\+?[0-9]{7,15}$'),
  role        TEXT NOT NULL CHECK (role IN ('worker', 'customer')),
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Users can read their own profile; workers are publicly readable for search
CREATE POLICY "profiles_select_own" ON public.profiles
  FOR SELECT USING (auth.uid() = id);

CREATE POLICY "profiles_insert_own" ON public.profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "profiles_update_own" ON public.profiles
  FOR UPDATE USING (auth.uid() = id);
```

#### `worker_profiles`

```sql
CREATE TABLE public.worker_profiles (
  id                       UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name                TEXT NOT NULL,
  phone                    TEXT NOT NULL CHECK (phone ~ '^\+?[0-9]{7,15}$'),
  photo_url                TEXT,
  bio                      TEXT CHECK (char_length(bio) <= 500),
  skills                   TEXT[] NOT NULL,
  hourly_rate              NUMERIC(8,2) NOT NULL CHECK (hourly_rate BETWEEN 1 AND 99999),
  city                     TEXT NOT NULL,
  is_available             BOOLEAN NOT NULL DEFAULT false,
  average_rating           NUMERIC(3,2) NOT NULL DEFAULT 0.00,
  completed_bookings_count INTEGER NOT NULL DEFAULT 0,
  location                 GEOGRAPHY(POINT, 4326),
  updated_at               TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX worker_profiles_location_idx
  ON public.worker_profiles USING GIST (location);

CREATE INDEX worker_profiles_available_idx
  ON public.worker_profiles (is_available)
  WHERE is_available = true;

ALTER TABLE public.worker_profiles ENABLE ROW LEVEL SECURITY;

-- Any authenticated user can read worker profiles (for search)
CREATE POLICY "worker_profiles_select_all" ON public.worker_profiles
  FOR SELECT USING (auth.role() = 'authenticated');

-- Only the worker themselves can insert/update their own profile
CREATE POLICY "worker_profiles_insert_own" ON public.worker_profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "worker_profiles_update_own" ON public.worker_profiles
  FOR UPDATE USING (auth.uid() = id);
```

#### `bookings`

```sql
CREATE TABLE public.bookings (
  id                   UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  customer_id          UUID NOT NULL REFERENCES auth.users(id),
  worker_id            UUID NOT NULL REFERENCES auth.users(id),
  job_description      TEXT NOT NULL CHECK (char_length(job_description) BETWEEN 1 AND 300),
  preferred_date       DATE NOT NULL,
  preferred_start_time TIME NOT NULL,
  status               TEXT NOT NULL DEFAULT 'pending'
                         CHECK (status IN ('pending','accepted','in_progress','completed','cancelled')),
  created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at           TIMESTAMPTZ
);

CREATE INDEX bookings_worker_id_idx    ON public.bookings (worker_id);
CREATE INDEX bookings_customer_id_idx  ON public.bookings (customer_id);
CREATE INDEX bookings_status_idx       ON public.bookings (status);

ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "bookings_select_participant" ON public.bookings
  FOR SELECT USING (auth.uid() = customer_id OR auth.uid() = worker_id);

CREATE POLICY "bookings_insert_customer" ON public.bookings
  FOR INSERT WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "bookings_update_participant" ON public.bookings
  FOR UPDATE USING (auth.uid() = customer_id OR auth.uid() = worker_id);
```

#### `ratings`

```sql
CREATE TABLE public.ratings (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id   UUID NOT NULL UNIQUE REFERENCES public.bookings(id),
  worker_id    UUID NOT NULL REFERENCES auth.users(id),
  customer_id  UUID NOT NULL REFERENCES auth.users(id),
  score        SMALLINT NOT NULL CHECK (score BETWEEN 1 AND 5),
  review_text  TEXT CHECK (char_length(review_text) <= 300),
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX ratings_worker_id_idx ON public.ratings (worker_id);

ALTER TABLE public.ratings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "ratings_select_all_authenticated" ON public.ratings
  FOR SELECT USING (auth.role() = 'authenticated');

CREATE POLICY "ratings_insert_customer" ON public.ratings
  FOR INSERT WITH CHECK (auth.uid() = customer_id);
```

#### `fcm_tokens`

```sql
CREATE TABLE public.fcm_tokens (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  token      TEXT NOT NULL,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (user_id, token)
);

ALTER TABLE public.fcm_tokens ENABLE ROW LEVEL SECURITY;

CREATE POLICY "fcm_tokens_own" ON public.fcm_tokens
  FOR ALL USING (auth.uid() = user_id);
```

### PostGIS RPC Function

```sql
-- Callable via supabase.rpc('search_workers_nearby', {...})
CREATE OR REPLACE FUNCTION public.search_workers_nearby(
  p_lat       FLOAT,
  p_lng       FLOAT,
  p_skill     TEXT,
  p_radius_m  FLOAT DEFAULT 50000,
  p_limit     INT   DEFAULT 20
)
RETURNS TABLE (
  worker_id       UUID,
  full_name       TEXT,
  photo_url       TEXT,
  skills          TEXT[],
  average_rating  NUMERIC,
  hourly_rate     NUMERIC,
  distance_km     FLOAT
)
LANGUAGE sql STABLE AS $$
  SELECT
    wp.id,
    wp.full_name,
    wp.photo_url,
    wp.skills,
    wp.average_rating,
    wp.hourly_rate,
    ST_Distance(
      wp.location::geography,
      ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography
    ) / 1000.0 AS distance_km
  FROM public.worker_profiles wp
  WHERE
    wp.is_available = true
    AND p_skill = ANY(wp.skills)
    AND ST_DWithin(
      wp.location::geography,
      ST_SetSRID(ST_MakePoint(p_lng, p_lat), 4326)::geography,
      p_radius_m
    )
  ORDER BY distance_km ASC
  LIMIT p_limit;
$$;
```

### Database Trigger — Recalculate Average Rating

```sql
CREATE OR REPLACE FUNCTION public.recalculate_worker_rating()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  UPDATE public.worker_profiles
  SET average_rating = (
    SELECT ROUND(AVG(score)::NUMERIC, 2)
    FROM public.ratings
    WHERE worker_id = NEW.worker_id
  )
  WHERE id = NEW.worker_id;
  RETURN NEW;
END;
$$;

CREATE TRIGGER after_rating_insert
  AFTER INSERT ON public.ratings
  FOR EACH ROW EXECUTE FUNCTION public.recalculate_worker_rating();
```

### Database Trigger — Increment Completed Bookings

```sql
CREATE OR REPLACE FUNCTION public.increment_completed_bookings()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
  IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
    UPDATE public.worker_profiles
    SET completed_bookings_count = completed_bookings_count + 1
    WHERE id = NEW.worker_id;
  END IF;
  RETURN NEW;
END;
$$;

CREATE TRIGGER after_booking_completed
  AFTER UPDATE ON public.bookings
  FOR EACH ROW EXECUTE FUNCTION public.increment_completed_bookings();
```


---

## Flutter Project Structure

```
lib/
├── main.dart                        # App entry point, Firebase + Supabase init
├── app.dart                         # MaterialApp.router with GoRouter
│
├── core/
│   ├── supabase_client.dart         # Supabase.instance singleton accessor
│   ├── constants.dart               # Bucket names, table names, skill list
│   ├── exceptions.dart              # AppException, LocationTimeoutException, etc.
│   ├── validators.dart              # Email, phone, password, rate validators
│   └── extensions.dart             # String, DateTime, BookingStatus extensions
│
├── models/
│   ├── enums.dart                   # UserRole, SkillCategory, BookingStatus
│   ├── user_profile.dart
│   ├── worker_profile.dart
│   ├── worker_search_result.dart
│   ├── booking.dart
│   ├── rating.dart
│   ├── worker_profile_input.dart
│   ├── booking_input.dart
│   ├── rating_input.dart
│   └── events.dart
│
├── services/
│   ├── auth_service.dart
│   ├── worker_service.dart
│   ├── search_service.dart
│   ├── booking_service.dart
│   ├── rating_service.dart
│   ├── storage_service.dart
│   ├── location_service.dart
│   ├── realtime_service.dart
│   └── notification_service.dart
│
├── providers/
│   ├── auth_provider.dart           # authStateProvider, currentUserProvider
│   ├── worker_provider.dart         # workerProfileProvider, availabilityProvider
│   ├── search_provider.dart         # searchResultsProvider, searchParamsProvider
│   ├── booking_provider.dart        # workerBookingsProvider, customerBookingsProvider
│   ├── rating_provider.dart         # workerRatingsProvider
│   ├── realtime_provider.dart       # realtimeServiceProvider
│   └── notification_provider.dart  # fcmTokenProvider
│
├── router/
│   └── app_router.dart              # GoRouter configuration
│
└── features/
    ├── auth/
    │   ├── screens/
    │   │   ├── login_screen.dart
    │   │   └── register_screen.dart
    │   └── widgets/
    │       ├── auth_form_field.dart
    │       └── role_selector.dart
    │
    ├── worker/
    │   ├── screens/
    │   │   ├── worker_home_screen.dart
    │   │   ├── worker_profile_edit_screen.dart
    │   │   └── worker_bookings_screen.dart
    │   └── widgets/
    │       ├── availability_toggle.dart
    │       └── booking_request_card.dart
    │
    ├── customer/
    │   ├── screens/
    │   │   ├── customer_home_screen.dart
    │   │   ├── search_results_screen.dart
    │   │   ├── worker_detail_screen.dart
    │   │   └── customer_bookings_screen.dart
    │   └── widgets/
    │       ├── skill_filter_chip.dart
    │       ├── worker_search_card.dart
    │       └── booking_form.dart
    │
    ├── booking/
    │   ├── screens/
    │   │   └── booking_detail_screen.dart
    │   └── widgets/
    │       ├── booking_status_badge.dart
    │       └── rating_prompt_card.dart
    │
    └── profile/
        ├── screens/
        │   └── profile_screen.dart
        └── widgets/
            └── profile_photo_picker.dart
```


---

## Riverpod Providers

```dart
// lib/providers/auth_provider.dart

/// Exposes the raw Supabase auth state stream.
@riverpod
Stream<AuthState> authState(AuthStateRef ref) =>
    Supabase.instance.client.auth.onAuthStateChange;

/// Resolves the current user's role from the profiles table.
@riverpod
Future<UserRole?> currentUserRole(CurrentUserRoleRef ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return null;
  final data = await Supabase.instance.client
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .single();
  return UserRole.values.byName(data['role'] as String);
}
```

```dart
// lib/providers/worker_provider.dart

/// Fetches and caches the worker's own profile.
@riverpod
Future<WorkerProfile?> workerProfile(WorkerProfileRef ref, String workerId) async {
  return ref.read(workerServiceProvider).getProfile(workerId);
}

/// Notifier that manages availability toggle with optimistic UI + rollback.
@riverpod
class AvailabilityNotifier extends _$AvailabilityNotifier {
  @override
  Future<bool> build(String workerId) async {
    final profile = await ref.watch(workerProfileProvider(workerId).future);
    return profile?.isAvailable ?? false;
  }

  Future<void> toggle() async { /* optimistic update + rollback on error */ }
}
```

```dart
// lib/providers/search_provider.dart

@freezed
class SearchParams with _$SearchParams {
  const factory SearchParams({
    required SkillCategory skill,
    required double latitude,
    required double longitude,
  }) = _SearchParams;
}

/// Holds the current search parameters (null = no search yet).
@riverpod
class SearchParamsNotifier extends _$SearchParamsNotifier {
  @override
  SearchParams? build() => null;
  void update(SearchParams params) => state = params;
}

/// Executes the search whenever params change.
@riverpod
Future<List<WorkerSearchResult>> searchResults(SearchResultsRef ref) async {
  final params = ref.watch(searchParamsNotifierProvider);
  if (params == null) return [];
  return ref.read(searchServiceProvider).searchWorkers(
    skill: params.skill,
    latitude: params.latitude,
    longitude: params.longitude,
  );
}
```

```dart
// lib/providers/booking_provider.dart

@riverpod
Future<List<Booking>> workerBookings(WorkerBookingsRef ref, String workerId) =>
    ref.read(bookingServiceProvider).getBookingsForWorker(workerId);

@riverpod
Future<List<Booking>> customerBookings(CustomerBookingsRef ref, String customerId) =>
    ref.read(bookingServiceProvider).getBookingsForCustomer(customerId);

@riverpod
class BookingActionNotifier extends _$BookingActionNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> updateStatus(String bookingId, BookingStatus status, String actorId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() =>
        ref.read(bookingServiceProvider).updateBookingStatus(
          bookingId: bookingId,
          newStatus: status,
          actorId: actorId,
        ));
  }
}
```

```dart
// lib/providers/rating_provider.dart

@riverpod
Future<List<Rating>> workerRatings(WorkerRatingsRef ref, String workerId) =>
    ref.read(ratingServiceProvider).getRatingsForWorker(workerId);

@riverpod
Future<Rating?> bookingRating(BookingRatingRef ref, String bookingId) =>
    ref.read(ratingServiceProvider).getRatingForBooking(bookingId);

@riverpod
class RatingNotifier extends _$RatingNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> submit(RatingInput input) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
        () => ref.read(ratingServiceProvider).submitRating(input));
  }
}
```

```dart
// lib/providers/realtime_provider.dart

/// Singleton RealtimeService, disposed with the provider.
@riverpod
RealtimeService realtimeService(RealtimeServiceRef ref) {
  final service = RealtimeService(Supabase.instance.client);
  ref.onDispose(service.dispose);
  return service;
}

/// Streams availability events for a list of worker IDs.
@riverpod
Stream<WorkerAvailabilityEvent> workerAvailabilityStream(
    WorkerAvailabilityStreamRef ref, List<String> workerIds) =>
    ref.watch(realtimeServiceProvider).subscribeToWorkerAvailability(workerIds);

/// Streams booking status events for the current user.
@riverpod
Stream<BookingStatusEvent> bookingStatusStream(
    BookingStatusStreamRef ref, String userId) =>
    ref.watch(realtimeServiceProvider).subscribeToBookingChanges(userId);
```


---

## GoRouter Routing Configuration

GoRouter uses `StatefulShellRoute.indexedStack` to implement the bottom navigation bar with independent navigation stacks per tab. A `redirect` guard checks auth state before allowing access to protected routes.

```dart
// lib/router/app_router.dart

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLoggedIn = Supabase.instance.client.auth.currentSession != null;
      final isAuthRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return null; // role-based redirect handled post-login
      return null;
    },
    routes: [
      // ── Auth routes ──────────────────────────────────────────────
      GoRoute(path: '/login',    builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),

      // ── Worker shell ─────────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => WorkerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/worker/home',
              builder: (_, __) => const WorkerHomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/worker/bookings',
              builder: (_, __) => const WorkerBookingsScreen(),
              routes: [
                GoRoute(
                  path: ':bookingId',
                  builder: (_, state) =>
                      BookingDetailScreen(bookingId: state.pathParameters['bookingId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/worker/profile',
              builder: (_, __) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (_, __) => const WorkerProfileEditScreen(),
                ),
              ],
            ),
          ]),
        ],
      ),

      // ── Customer shell ───────────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => CustomerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/search',
              builder: (_, __) => const CustomerHomeScreen(),
              routes: [
                GoRoute(
                  path: 'results',
                  builder: (_, __) => const SearchResultsScreen(),
                  routes: [
                    GoRoute(
                      path: 'worker/:workerId',
                      builder: (_, state) =>
                          WorkerDetailScreen(workerId: state.pathParameters['workerId']!),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/bookings',
              builder: (_, __) => const CustomerBookingsScreen(),
              routes: [
                GoRoute(
                  path: ':bookingId',
                  builder: (_, state) =>
                      BookingDetailScreen(bookingId: state.pathParameters['bookingId']!),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/profile',
              builder: (_, __) => const ProfileScreen(),
            ),
          ]),
        ],
      ),
    ],
  );
}
```

### Route Map Summary

| Path | Screen | Role |
|---|---|---|
| `/login` | LoginScreen | Public |
| `/register` | RegisterScreen | Public |
| `/worker/home` | WorkerHomeScreen | Worker |
| `/worker/bookings` | WorkerBookingsScreen | Worker |
| `/worker/bookings/:bookingId` | BookingDetailScreen | Worker |
| `/worker/profile` | ProfileScreen | Worker |
| `/worker/profile/edit` | WorkerProfileEditScreen | Worker |
| `/customer/search` | CustomerHomeScreen | Customer |
| `/customer/search/results` | SearchResultsScreen | Customer |
| `/customer/search/results/worker/:workerId` | WorkerDetailScreen | Customer |
| `/customer/bookings` | CustomerBookingsScreen | Customer |
| `/customer/bookings/:bookingId` | BookingDetailScreen | Customer |
| `/customer/profile` | ProfileScreen | Customer |


---

## Screens and Widget Trees

### LoginScreen

```
LoginScreen (ConsumerWidget)
└── Scaffold
    └── SingleChildScrollView
        └── Column
            ├── AppLogo
            ├── AuthFormField (email)
            ├── AuthFormField (password, obscured)
            ├── ElevatedButton "Login"
            ├── TextButton "Register"
            └── ErrorBanner (conditional)
```

### RegisterScreen

```
RegisterScreen (ConsumerStatefulWidget)
└── Scaffold
    └── SingleChildScrollView
        └── Column
            ├── AuthFormField (full name)
            ├── AuthFormField (email)
            ├── AuthFormField (password)
            ├── AuthFormField (phone)
            ├── RoleSelector (Worker / Customer toggle)
            ├── ElevatedButton "Register"
            └── ErrorBanner (conditional)
```

### WorkerShell / CustomerShell

```
WorkerShell (StatefulWidget)
└── Scaffold
    ├── body: shell.currentIndex child
    └── BottomNavigationBar
        ├── Tab 0: Home (house icon)
        ├── Tab 1: Bookings (calendar icon)
        └── Tab 2: Profile (person icon)
```

### WorkerHomeScreen

```
WorkerHomeScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar "Namma Kelsa"
    └── Column
        ├── AvailabilityToggle
        │   ├── Switch widget
        │   └── Text "Available" / "Unavailable"
        ├── SizedBox
        └── Text "Pending Requests: N" (badge)
```

### WorkerBookingsScreen

```
WorkerBookingsScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar "My Bookings"
    └── RefreshIndicator
        └── ListView.builder
            └── BookingRequestCard (per booking)
                ├── CustomerName + Avatar
                ├── JobDescription (truncated)
                ├── PreferredDate + Time
                ├── BookingStatusBadge
                └── ActionButtons (Accept / Decline / Start / Finish)
```

### CustomerHomeScreen (Search)

```
CustomerHomeScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar "Find a Worker"
    └── Column
        ├── SkillFilterChip row (horizontal scroll)
        ├── ElevatedButton "Search Nearby"
        └── LoadingIndicator (conditional)
```

### SearchResultsScreen

```
SearchResultsScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar "Results"
    ├── RealtimeStatusBanner (if subscription dropped)
    └── ListView.builder
        └── WorkerSearchCard (per result)
            ├── CircleAvatar (photo)
            ├── Column
            │   ├── Text workerName
            │   ├── SkillChips row
            │   ├── Row: StarRating + averageRating
            │   ├── Text "₹hourlyRate/hr"
            │   └── Text "distanceKm km away"
            └── AvailabilityDot (green/grey, realtime-updated)
```

### WorkerDetailScreen

```
WorkerDetailScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar workerName
    └── SingleChildScrollView
        └── Column
            ├── ProfilePhotoHero
            ├── Text bio
            ├── SkillChips
            ├── Row: ₹rate | ★ rating | N bookings
            ├── Divider
            ├── Text "Reviews"
            ├── ListView (ratings, non-scrollable)
            │   └── RatingTile (score + reviewText + date)
            ├── Divider
            └── BookingForm
                ├── TextFormField (job description)
                ├── DatePicker
                ├── TimePicker
                └── ElevatedButton "Book Now"
```

### CustomerBookingsScreen

```
CustomerBookingsScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar "My Bookings"
    └── RefreshIndicator
        └── ListView.builder
            └── BookingCard
                ├── WorkerAvatar + WorkerName
                ├── BookingStatusBadge
                ├── PreferredDate
                └── onTap → BookingDetailScreen
```

### BookingDetailScreen

```
BookingDetailScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar "Booking Details"
    └── SingleChildScrollView
        └── Column
            ├── BookingStatusBadge (large)
            ├── WorkerInfo (name, photo)
            ├── JobDescription
            ├── PreferredDate + Time
            ├── WorkerPhone (visible only when status = accepted)
            ├── CancelButton (customer, pending only)
            └── RatingPromptCard (customer, completed + not yet rated)
                ├── StarRatingInput (1–5)
                ├── TextFormField (optional review)
                └── ElevatedButton "Submit Rating"
```

### ProfileScreen

```
ProfileScreen (ConsumerWidget)
└── Scaffold
    ├── AppBar "Profile"
    └── Column
        ├── CircleAvatar (photo)
        ├── Text fullName
        ├── Text email
        ├── Text phone
        ├── TextButton "Edit Profile" (worker only)
        └── ElevatedButton "Logout"
```


---

## Supabase Realtime Subscription Strategy

### Channel Design

Two channel types are used, both using the **Postgres Changes** feature:

| Channel | Table | Event | Filter | Consumer |
|---|---|---|---|---|
| `worker-availability` | `worker_profiles` | `UPDATE` | `id=in.(id1,id2,...)` | SearchResultsScreen |
| `booking-changes-{userId}` | `bookings` | `INSERT,UPDATE` | `worker_id=eq.{id}` or `customer_id=eq.{id}` | Bookings screens |

### Subscription Lifecycle

```dart
// RealtimeService manages channel lifecycle

class RealtimeService {
  final SupabaseClient _client;
  final Map<String, RealtimeChannel> _channels = {};

  Stream<WorkerAvailabilityEvent> subscribeToWorkerAvailability(
      List<String> workerIds) {
    final controller = StreamController<WorkerAvailabilityEvent>.broadcast();
    final channel = _client
        .channel('worker-availability')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'worker_profiles',
          callback: (payload) {
            final id = payload.newRecord['id'] as String;
            if (workerIds.contains(id)) {
              controller.add(WorkerAvailabilityEvent(
                workerId: id,
                isAvailable: payload.newRecord['is_available'] as bool,
              ));
            }
          },
        )
        .subscribe();
    _channels['worker-availability'] = channel;
    return controller.stream;
  }

  void pauseAll() {
    for (final ch in _channels.values) {
      ch.unsubscribe();
    }
  }

  void resumeAll() {
    // Re-subscribe all channels; callers re-watch providers
  }

  void dispose() {
    for (final ch in _channels.values) {
      _client.removeChannel(ch);
    }
    _channels.clear();
  }
}
```

### App Lifecycle Integration

```dart
// In app.dart — AppLifecycleObserver
class _AppLifecycleObserver extends WidgetsBindingObserver {
  final RealtimeService realtimeService;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      realtimeService.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      realtimeService.resumeAll();
      // Trigger re-sync by invalidating relevant providers
    }
  }
}
```

### Subscription Error Handling

When a channel subscription drops (status `CHANNEL_ERROR` or `TIMED_OUT`), the `RealtimeService` emits a `SubscriptionErrorEvent`. The UI layer listens and shows a `RealtimeStatusBanner` widget. The service attempts automatic re-subscription with exponential backoff (1 s, 2 s, 4 s, max 30 s).

---

## Storage Bucket Configuration

### Bucket: `profile-photos`

| Setting | Value |
|---|---|
| Bucket name | `profile-photos` |
| Public | `true` (CDN-served public URLs) |
| Allowed MIME types | `image/jpeg`, `image/png` |
| Max file size | 5 MB (5,242,880 bytes) |
| File path pattern | `{userId}/avatar.{ext}` |

### Upload Flow

```dart
// StorageService.uploadProfilePhoto
Future<String> uploadProfilePhoto({
  required String userId,
  required File imageFile,
}) async {
  // 1. Validate MIME type
  final mimeType = lookupMimeType(imageFile.path);
  if (mimeType != 'image/jpeg' && mimeType != 'image/png') {
    throw AppException('Only JPEG and PNG images are supported.');
  }

  // 2. Validate file size
  final bytes = await imageFile.length();
  if (bytes > 5 * 1024 * 1024) {
    throw AppException('Image size must not exceed 5 MB.');
  }

  // 3. Upload (upsert to overwrite existing avatar)
  final ext = mimeType == 'image/jpeg' ? 'jpg' : 'png';
  final path = '$userId/avatar.$ext';
  await Supabase.instance.client.storage
      .from('profile-photos')
      .upload(path, imageFile,
          fileOptions: FileOptions(upsert: true, contentType: mimeType));

  // 4. Return public URL
  return Supabase.instance.client.storage
      .from('profile-photos')
      .getPublicUrl(path);
}
```

### Storage RLS Policy

```sql
-- Only the authenticated user can upload to their own folder
CREATE POLICY "storage_upload_own" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'profile-photos'
    AND auth.uid()::text = (storage.foldername(name))[1]
  );

-- Public read for all profile photos
CREATE POLICY "storage_read_public" ON storage.objects
  FOR SELECT USING (bucket_id = 'profile-photos');
```

---

## Push Notification Architecture

### FCM Integration

1. `firebase_messaging` package initializes in `main.dart` before `runApp`.
2. On first post-login launch, `NotificationService.requestPermission()` is called once.
3. The FCM token is saved to the `fcm_tokens` table via `NotificationService.saveFcmToken`.
4. A Supabase Edge Function (`send-notification`) is triggered by database events (new booking INSERT, booking status UPDATE) and calls the FCM HTTP v1 API.

### Notification Payload Format

**Worker — new booking:**
```json
{
  "title": "New Booking Request",
  "body": "Ravi Kumar: Fix leaking pipe in kit…",
  "data": { "type": "new_booking", "bookingId": "uuid" }
}
```

**Customer — status change:**
```json
{
  "title": "Booking Update",
  "body": "Your booking with Suresh has been accepted.",
  "data": { "type": "booking_status", "bookingId": "uuid", "status": "accepted" }
}
```

### Denied Permission Fallback

When permission is denied, the app tracks unread booking events in a local `unread_bookings` table (SQLite via `sqflite`). A badge count is shown on the Bookings tab icon using a `Badge` widget wrapping the `BottomNavigationBarItem`.


---

## Error Handling

### Error Hierarchy

```dart
// lib/core/exceptions.dart

sealed class AppException implements Exception {
  final String message;
  const AppException(this.message);
}

class NetworkException extends AppException {
  const NetworkException() : super('No internet connection. Please check your network and try again.');
}

class ServerException extends AppException {
  const ServerException() : super('Something went wrong. Please try again later.');
}

class AuthException extends AppException {
  const AuthException(super.message);
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class LocationTimeoutException extends AppException {
  const LocationTimeoutException() : super('Location could not be determined. Please enable GPS.');
}

class StorageException extends AppException {
  const StorageException(super.message);
}

class BookingConflictException extends AppException {
  const BookingConflictException(super.message);
}

class SessionExpiredException extends AppException {
  const SessionExpiredException() : super('Your session has expired. Please log in again.');
}
```

### Loading Indicator Strategy

The 300 ms threshold is implemented with a `DelayedLoadingOverlay` widget:

```dart
class DelayedLoadingOverlay extends StatefulWidget {
  final bool isLoading;
  final Widget child;
  static const _threshold = Duration(milliseconds: 300);
  // Shows CircularProgressIndicator only after 300 ms of isLoading == true
}
```

All `AsyncNotifier` states use `AsyncValue.when()` with this widget to conditionally show loading.

### Booking Status Transition Guard

```dart
// BookingService validates transitions server-side before DB update
const _validTransitions = {
  BookingStatus.pending: {BookingStatus.accepted, BookingStatus.cancelled},
  BookingStatus.accepted: {BookingStatus.inProgress, BookingStatus.cancelled},
  BookingStatus.inProgress: {BookingStatus.completed},
  BookingStatus.completed: {},
  BookingStatus.cancelled: {},
};
```

---

## Testing Strategy

### Unit Tests

- `AuthService`: registration validation (email format, password length, phone format, missing fields)
- `WorkerService`: profile validation (skill selection, hourly rate range, bio length)
- `StorageService`: MIME type and file size validation
- `BookingService`: status transition guard, duplicate booking check, past-date check
- `RatingService`: score range validation, duplicate rating rejection
- `SearchService`: result ordering, availability filter, radius filter
- `Validators`: all validator functions with boundary values

### Integration Tests

- Supabase Auth: register → login → logout flow
- Worker profile: create → update → fetch round-trip
- Booking lifecycle: create → accept → start → complete
- Rating submission and average recalculation

### Widget Tests

- `AvailabilityToggle`: renders correct label, calls toggle on tap
- `BookingRequestCard`: renders all fields, action buttons trigger correct callbacks
- `WorkerSearchCard`: displays distance, rating, rate correctly
- `RatingPromptCard`: visible only for completed unrated bookings within 30 days

### Property-Based Tests

See Correctness Properties section below. Uses the `dart_test` framework with a property-based testing library (`fast_check` or `propcheck`). Each property test runs a minimum of 100 iterations.


---

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system — essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*

**Property Reflection:** After prework analysis, the following consolidations were made:
- Requirements 3.5 and 3.6 (availability filter) are combined into one property covering both directions.
- Requirements 6.3, 6.4, 6.5, 6.6, 7.5 (valid status transitions) are combined into one property.
- Requirements 6.8 and 7.6 (invalid status transitions) are combined into one property.
- Requirements 8.5 and 8.6 (average rating calculation) are combined into one property.
- Requirements 2.9 is covered by the same property as 2.2 (profile round-trip).
- Requirements 4.3 is covered by the availability filter property (3.5/3.6).

---

### Property 1: Valid Registration Inputs Are Accepted

*For any* registration input where the email matches RFC 5322 format, the password is at least 8 characters, the full name is between 1 and 100 characters, the phone matches the pattern `^\+?[0-9]{7,15}$`, and the role is either Worker or Customer, the Auth_Service SHALL successfully create an account and a corresponding profile record.

**Validates: Requirements 1.2**

---

### Property 2: Password Length Validation

*For any* string of length less than 8 characters used as a password in a registration attempt, the Auth_Service SHALL reject the registration and return an error message stating "Password must be at least 8 characters." *For any* string of length 8 or more characters, the password length check SHALL pass.

**Validates: Requirements 1.4**

---

### Property 3: Missing Registration Fields Are Identified

*For any* registration attempt where one or more required fields (email, password, full name, phone, role) are missing or empty, the Auth_Service SHALL return an error that identifies each missing field.

**Validates: Requirements 1.9**

---

### Property 4: Invalid Phone Numbers Are Rejected

*For any* string that does not match the pattern `^\+?[0-9]{7,15}$` (e.g., fewer than 7 digits, more than 15 digits, contains non-digit characters other than a leading `+`), the Auth_Service and Worker_Service SHALL reject the input and return an error indicating the invalid phone number format.

**Validates: Requirements 1.10, 2.10**

---

### Property 5: Worker Profile Round-Trip

*For any* valid `WorkerProfileInput` (full name 1–100 chars, valid phone, bio ≤ 500 chars, at least one skill, hourly rate in [1, 99999], non-empty city), calling `createOrUpdateProfile` and then `getProfile` SHALL return a `WorkerProfile` whose fields match the input exactly.

**Validates: Requirements 2.2, 2.9**

---

### Property 6: Hourly Rate Boundary Validation

*For any* numeric value less than 1 or greater than 99,999 used as an hourly rate in a profile submission, the Worker_Service SHALL reject the submission and return an error stating "Hourly rate must be between 1 and 99,999 INR." *For any* value in the range [1, 99999], the hourly rate check SHALL pass.

**Validates: Requirements 2.4**

---

### Property 7: Profile Photo MIME Type Validation

*For any* file whose MIME type is not `image/jpeg` or `image/png`, the Storage_Service SHALL reject the upload and return an error stating "Only JPEG and PNG images are supported."

**Validates: Requirements 2.7**

---

### Property 8: Profile Photo Size Validation

*For any* file whose size in bytes exceeds 5,242,880 (5 MB), the Storage_Service SHALL reject the upload and return an error stating "Image size must not exceed 5 MB." *For any* file of size ≤ 5 MB with a valid MIME type, the size check SHALL pass.

**Validates: Requirements 2.8**

---

### Property 9: Profile Photo URL Round-Trip

*For any* valid image file (JPEG or PNG, ≤ 5 MB), uploading it via the Storage_Service and then reading the worker's profile SHALL return a `photoUrl` that is a non-empty string pointing to the uploaded file in the `profile-photos` bucket.

**Validates: Requirements 2.6**

---

### Property 10: Profile Upsert Idempotence

*For any* valid `WorkerProfileInput`, calling `createOrUpdateProfile` twice with the same `userId` SHALL result in exactly one profile record in the database (no duplicate rows), and the stored data SHALL reflect the most recent input.

**Validates: Requirements 2.11**

---

### Property 11: Availability Filter Correctness

*For any* worker with `is_available = false`, that worker SHALL NOT appear in any search result regardless of skill match or proximity. *For any* worker with `is_available = true` who matches the searched skill and is within the search radius, that worker SHALL appear in the search results.

**Validates: Requirements 3.5, 3.6, 4.3**

---

### Property 12: Search Results Ordered by Ascending Distance

*For any* search query with a given customer location and skill, the returned list of `WorkerSearchResult` items SHALL be ordered such that `results[i].distanceKm ≤ results[i+1].distanceKm` for all valid indices `i`.

**Validates: Requirements 4.1, 4.2**

---

### Property 13: Search Radius Enforcement

*For any* worker whose geographic location is more than 50 kilometres from the customer's search location, that worker SHALL NOT appear in any search result, regardless of skill match or availability.

**Validates: Requirements 4.7**

---

### Property 14: Search Result Count Limit

*For any* search query that would match more than 20 workers, the Search_Service SHALL return exactly 20 results, and those 20 results SHALL be the 20 workers with the smallest distance from the customer's location.

**Validates: Requirements 4.9**

---

### Property 15: Search Result Display Fields

*For any* `WorkerSearchResult`, the rendered `WorkerSearchCard` widget SHALL display the worker's name, at least one skill tag, the average rating rounded to one decimal place, the hourly rate rounded to two decimal places, and the distance in kilometres rounded to one decimal place.

**Validates: Requirements 4.6**

---

### Property 16: Worker Detail Screen Completeness

*For any* `WorkerProfile`, the `WorkerDetailScreen` SHALL render the worker's full name, profile photo (or placeholder), bio, skill list, hourly rate, average rating, total completed bookings count, and all associated `Rating` records.

**Validates: Requirements 5.1**

---

### Property 17: Booking Creation Round-Trip

*For any* valid `BookingInput` (non-empty job description ≤ 300 chars, preferred date ≥ today, valid worker and customer IDs), calling `createBooking` SHALL return a `Booking` with `status = pending` and all input fields (jobDescription, preferredDate, preferredStartTime, customerId, workerId) preserved exactly.

**Validates: Requirements 5.2**

---

### Property 18: Past Date Booking Rejection

*For any* `BookingInput` where `preferredDate` is strictly before today's date, the Booking_Service SHALL reject the request and return an error stating "Preferred date must be today or a future date."

**Validates: Requirements 5.5**

---

### Property 19: Valid Booking Status Transitions

*For any* booking in a given status, applying a transition that is in the valid set `{pending→accepted, pending→cancelled, accepted→in_progress, accepted→cancelled, in_progress→completed}` SHALL succeed and the booking's status SHALL be updated to the new status.

**Validates: Requirements 6.3, 6.4, 6.5, 6.6, 7.5**

---

### Property 20: Invalid Booking Status Transitions Are Rejected

*For any* (currentStatus, newStatus) pair that is NOT in the valid transitions set, the Booking_Service SHALL reject the update and return an error indicating the transition is invalid. This covers all transitions from `completed`, all transitions from `cancelled`, and any non-permitted forward transitions.

**Validates: Requirements 6.8, 7.6**

---

### Property 21: Bookings List Sorted by Creation Date Descending

*For any* list of bookings retrieved for a worker or customer, the list SHALL be ordered such that `bookings[i].createdAt ≥ bookings[i+1].createdAt` for all valid indices `i`.

**Validates: Requirements 6.1**

---

### Property 22: Customer Booking List Display Fields

*For any* list of customer bookings, each displayed booking item SHALL show the booking's current status, the preferred date, the worker's name, and the worker's profile photo (or placeholder).

**Validates: Requirements 7.1**

---

### Property 23: Rating Prompt Visibility Rule

*For any* booking with `status = completed`, the rating prompt SHALL be visible to the customer if and only if no rating has been submitted for that booking AND the number of days elapsed since the booking's completion date is ≤ 30.

**Validates: Requirements 8.1**

---

### Property 24: Rating Submission Round-Trip

*For any* valid `RatingInput` (score in [1, 5], optional review ≤ 300 chars, booking in `completed` status), calling `submitRating` and then `getRatingForBooking` SHALL return a `Rating` whose `score`, `reviewText`, `bookingId`, `workerId`, and `customerId` match the input exactly.

**Validates: Requirements 8.2**

---

### Property 25: Rating Submission Idempotence (Uniqueness)

*For any* booking, submitting a rating for it a second time SHALL always be rejected with an error indicating a rating has already been submitted for this booking. The first submission SHALL always succeed (given valid input).

**Validates: Requirements 8.3**

---

### Property 26: Rating Only for Completed Bookings

*For any* booking whose status is in `{pending, accepted, in_progress, cancelled}`, attempting to submit a rating SHALL be rejected with an error indicating ratings can only be submitted for completed bookings.

**Validates: Requirements 8.4**

---

### Property 27: Average Rating Arithmetic Correctness

*For any* sequence of `n` ratings submitted for a worker with scores `s₁, s₂, …, sₙ`, the worker's `average_rating` field SHALL equal `round((s₁ + s₂ + … + sₙ) / n, 2)` (arithmetic mean rounded to two decimal places).

**Validates: Requirements 8.5, 8.6**

---

### Property 28: Invalid Rating Score Rejection

*For any* integer score less than 1 or greater than 5, the Rating_Service SHALL reject the submission. *For any* review text whose character length exceeds 300, the Rating_Service SHALL reject the submission.

**Validates: Requirements 8.7**


---

## pubspec.yaml Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter

  # Backend
  supabase_flutter: ^2.5.0

  # State management
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5

  # Navigation
  go_router: ^14.2.0

  # Firebase / FCM
  firebase_core: ^3.3.0
  firebase_messaging: ^15.1.0

  # Location
  geolocator: ^12.0.0

  # Image handling
  image_picker: ^1.1.2
  mime: ^1.0.5

  # Local storage (unread notifications fallback)
  sqflite: ^2.3.3+1
  path: ^1.9.0

  # Data classes
  freezed_annotation: ^2.4.4
  json_annotation: ^4.9.0

  # Utilities
  intl: ^0.19.0

dev_dependencies:
  flutter_test:
    sdk: flutter

  # Code generation
  build_runner: ^2.4.11
  freezed: ^2.5.2
  json_serializable: ^6.8.0
  riverpod_generator: ^2.4.0

  # Property-based testing
  propcheck: ^0.1.0   # or fast_check when available for Dart

  # Linting
  flutter_lints: ^4.0.0
```

