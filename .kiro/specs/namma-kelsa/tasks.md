# Implementation Plan: Namma-Kelsa

## Overview

Implement the Namma-Kelsa Flutter Android labor-marketplace app end-to-end. Tasks are ordered by dependency: infrastructure and core layer first, then data models, services, providers, routing, screens, realtime/notifications, and finally tests. Each task references the relevant requirements and design sections.

## Tasks

- [x] 1. Project setup and configuration
  - [x] 1.1 Initialise Flutter project and configure pubspec.yaml
    - Create `pubspec.yaml` with all pinned dependencies: `supabase_flutter: ^2.5.0`, `flutter_riverpod: ^2.5.1`, `riverpod_annotation: ^2.3.5`, `go_router: ^14.2.0`, `firebase_core: ^3.3.0`, `firebase_messaging: ^15.1.0`, `geolocator: ^12.0.0`, `image_picker: ^1.1.2`, `mime: ^1.0.5`, `sqflite: ^2.3.3+1`, `path: ^1.9.0`, `freezed_annotation: ^2.4.4`, `json_annotation: ^4.9.0`, `intl: ^0.19.0`
    - Add dev dependencies: `build_runner`, `freezed`, `json_serializable`, `riverpod_generator`, `propcheck`, `flutter_lints`
    - Run `flutter pub get`
    - _Requirements: all; Design: pubspec.yaml Dependencies_

  - [x] 1.2 Configure Firebase for Android
    - Add `google-services.json` to `android/app/`
    - Apply `com.google.gms.google-services` plugin in `android/app/build.gradle`
    - Set `minSdkVersion 21` and enable multidex
    - _Requirements: 10; Design: Push Notification Architecture_

  - [x] 1.3 Configure Supabase credentials
    - Create `lib/core/supabase_client.dart` exposing `Supabase.instance.client` accessor
    - Store `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `--dart-define` or a `.env` loader
    - _Requirements: all; Design: Architecture_


- [x] 2. Database migrations (SQL)
  - [x] 2.1 Create `profiles` table with RLS policies
    - Write migration SQL for `public.profiles` with CHECK constraints, RLS enable, and three policies (`profiles_select_own`, `profiles_insert_own`, `profiles_update_own`)
    - _Requirements: 1.2; Design: Database Schema — profiles_

  - [x] 2.2 Create `worker_profiles` table with PostGIS column and indexes
    - Write migration SQL for `public.worker_profiles` including `GEOGRAPHY(POINT,4326)` column, GIST index on `location`, partial index on `is_available`, and RLS policies
    - _Requirements: 2.1, 3.1, 4.1; Design: Database Schema — worker_profiles_

  - [x] 2.3 Create `bookings` table with RLS policies
    - Write migration SQL for `public.bookings` with status CHECK constraint, three indexes, and RLS policies
    - _Requirements: 5.2, 6.1, 7.1; Design: Database Schema — bookings_

  - [x] 2.4 Create `ratings` table with RLS policies
    - Write migration SQL for `public.ratings` with UNIQUE constraint on `booking_id`, score CHECK, and RLS policies
    - _Requirements: 8.2, 8.3; Design: Database Schema — ratings_

  - [x] 2.5 Create `fcm_tokens` table with RLS policy
    - Write migration SQL for `public.fcm_tokens` with UNIQUE(user_id, token) and `fcm_tokens_own` policy
    - _Requirements: 10.1; Design: Database Schema — fcm_tokens_

  - [x] 2.6 Create PostGIS RPC `search_workers_nearby`
    - Write `CREATE OR REPLACE FUNCTION public.search_workers_nearby(...)` using `ST_DWithin` + `ST_Distance`, filtering `is_available = true` and `p_skill = ANY(skills)`, returning up to `p_limit` rows ordered by `distance_km ASC`
    - _Requirements: 4.1, 4.2, 4.3, 4.7, 4.9; Design: PostGIS RPC Function_

  - [x] 2.7 Create database triggers for rating recalculation and completed bookings count
    - Write `recalculate_worker_rating()` trigger function and `after_rating_insert` trigger
    - Write `increment_completed_bookings()` trigger function and `after_booking_completed` trigger
    - _Requirements: 8.5, 8.6; Design: Database Trigger sections_

  - [x] 2.8 Configure Supabase Storage bucket `profile-photos`
    - Create public bucket `profile-photos` with allowed MIME types `image/jpeg`, `image/png` and max size 5 MB
    - Apply `storage_upload_own` and `storage_read_public` RLS policies
    - _Requirements: 2.5, 2.7, 2.8; Design: Storage Bucket Configuration_


- [x] 3. Core layer
  - [x] 3.1 Implement `lib/core/exceptions.dart`
    - Define sealed class `AppException` and subclasses: `NetworkException`, `ServerException`, `AuthException`, `ValidationException`, `LocationTimeoutException`, `StorageException`, `BookingConflictException`, `SessionExpiredException` with exact error message strings from requirements
    - _Requirements: 1.3, 1.4, 1.6, 2.3, 2.4, 2.7, 2.8, 3.3, 4.4, 5.3, 5.4, 5.5, 5.6, 6.7, 6.8, 7.3, 7.6, 8.3, 8.4, 8.7, 12.1, 12.2, 12.6; Design: Error Handling_

  - [x] 3.2 Implement `lib/core/validators.dart`
    - Write pure functions: `validateEmail(String)`, `validatePassword(String)`, `validatePhone(String)`, `validateFullName(String)`, `validateBio(String)`, `validateHourlyRate(double)`, `validateJobDescription(String)`, `validateRatingScore(int)`, `validateReviewText(String)`
    - Each returns `null` on success or an error string on failure; use regex `^\+?[0-9]{7,15}$` for phone
    - _Requirements: 1.2, 1.4, 1.9, 1.10, 2.3, 2.4, 2.10, 5.4, 5.5, 8.7; Design: Components and Interfaces_

  - [x] 3.3 Implement `lib/core/constants.dart`
    - Define: `kProfilePhotosBucket`, table name constants, `kMaxSearchRadiusKm = 50.0`, `kMaxSearchResults = 20`, `kLocationTimeoutSeconds = 10`, `kLoadingThresholdMs = 300`, `kRatingWindowDays = 30`, `kSkillCategories` list
    - _Requirements: 4.7, 4.9, 4.4, 8.1, 12.3; Design: Architecture_

  - [x] 3.4 Implement `lib/core/extensions.dart`
    - Write extension methods: `BookingStatus.isValidTransitionTo(BookingStatus)` using the valid-transitions map, `String.truncateWithEllipsis(int maxLength)`, `DateTime.isToday`, `DateTime.isFuture`, `double.roundToOneDecimal()`, `double.roundToTwoDecimal()`
    - _Requirements: 5.5, 6.3–6.8, 7.5, 7.6, 10.2; Design: Booking Status Transition Guard_

  - [x] 3.5 Implement `lib/core/supabase_client.dart`
    - Expose `supabaseClient` getter returning `Supabase.instance.client`
    - _Requirements: all; Design: Architecture_


- [ ] 4. Data models (freezed + json_serializable)
  - [x] 4.1 Implement `lib/models/enums.dart`
    - Define `UserRole { worker, customer }`, `SkillCategory { plumber, electrician, carpenter, painter, cleaner, mason, welder, gardener }`, `BookingStatus { pending, accepted, inProgress, completed, cancelled }`
    - Add `toJson`/`fromJson` helpers for snake_case DB values
    - _Requirements: 1.1, 2.1, 5.2, 6.1; Design: Data Models — Enumerations_

  - [x] 4.2 Implement `lib/models/user_profile.dart`
    - `@freezed class UserProfile` with fields: `id`, `fullName`, `email`, `phone`, `role`, `createdAt`
    - Run `build_runner` to generate `.freezed.dart` and `.g.dart`
    - _Requirements: 1.2; Design: Data Models — UserProfile_

  - [x] 4.3 Implement `lib/models/worker_profile.dart`
    - `@freezed class WorkerProfile` with all fields including nullable `photoUrl`, `bio`, `latitude`, `longitude`
    - _Requirements: 2.1, 3.7, 4.6; Design: Data Models — WorkerProfile_

  - [x] 4.4 Implement `lib/models/worker_search_result.dart`
    - `@freezed class WorkerSearchResult` with `workerId`, `fullName`, `photoUrl`, `skills`, `averageRating`, `hourlyRate`, `distanceKm`
    - _Requirements: 4.6; Design: Data Models — WorkerSearchResult_

  - [x] 4.5 Implement `lib/models/booking.dart`
    - `@freezed class Booking` with all fields including nullable joined fields `workerName`, `workerPhotoUrl`, `workerPhone`, `customerName`
    - _Requirements: 5.2, 6.1, 7.1, 7.4; Design: Data Models — Booking_

  - [x] 4.6 Implement `lib/models/rating.dart`
    - `@freezed class Rating` with `id`, `bookingId`, `workerId`, `customerId`, `score`, `reviewText`, `createdAt`
    - _Requirements: 8.2; Design: Data Models — Rating_

  - [x] 4.7 Implement input and event models
    - Write plain Dart classes (no freezed needed): `WorkerProfileInput`, `BookingInput`, `RatingInput`
    - Write `WorkerAvailabilityEvent` and `BookingStatusEvent` in `lib/models/events.dart`
    - _Requirements: 2.1, 5.2, 8.2, 9.1–9.4; Design: Data Models — Input classes, events.dart_

  - [x] 4.8 Run code generation for all models
    - Execute `flutter pub run build_runner build --delete-conflicting-outputs`
    - Verify all `.freezed.dart` and `.g.dart` files are generated without errors
    - _Requirements: all model requirements; Design: pubspec.yaml Dependencies_


- [ ] 5. Service layer
  - [-] 5.1 Implement `lib/services/auth_service.dart`
    - Implement `register()`: validate all fields via `validators.dart`, call `Supabase.auth.signUp`, insert row into `profiles` table; throw `AuthException` with exact messages for duplicate email, short password, missing fields, invalid phone
    - Implement `login()`: call `Supabase.auth.signInWithPassword`; throw `AuthException("Invalid email or password.")` on failure
    - Implement `logout()`, `restoreSession()`, `refreshSession()`, `authStateChanges` stream, `currentUser`, `currentUserId`
    - _Requirements: 1.1–1.10; Design: AuthService_

  - [~] 5.2 Implement `lib/services/worker_service.dart`
    - Implement `createOrUpdateProfile(WorkerProfileInput)`: validate fields, upsert into `worker_profiles` (using `id` as conflict key), return `WorkerProfile`
    - Implement `getProfile(String workerId)`: select from `worker_profiles` by id
    - Implement `toggleAvailability(String workerId, bool isAvailable)`: update `is_available` field
    - Implement `getWorkersByIds(List<String> ids)`: batch select
    - Throw `ValidationException` for invalid skill list, hourly rate, phone, bio length
    - _Requirements: 2.1–2.11, 3.1–3.3; Design: WorkerService_

  - [-] 5.3 Implement `lib/services/storage_service.dart`
    - Implement `uploadProfilePhoto({userId, imageFile})`: validate MIME type using `lookupMimeType`, validate file size ≤ 5,242,880 bytes, upload with upsert to `profile-photos/{userId}/avatar.{ext}`, return public URL
    - Throw `StorageException` with exact messages for invalid MIME type and oversized file
    - _Requirements: 2.5–2.8; Design: StorageService, Storage Bucket Configuration_

  - [-] 5.4 Implement `lib/services/location_service.dart`
    - Implement `getCurrentLocation()`: call `Geolocator.getCurrentPosition()` with 10-second timeout; throw `LocationTimeoutException` if not resolved within 10 s
    - _Requirements: 4.4; Design: LocationService_

  - [~] 5.5 Implement `lib/services/search_service.dart`
    - Implement `searchWorkers({skill, latitude, longitude, radiusKm, limit})`: call `supabase.rpc('search_workers_nearby', params)` with `p_radius_m = radiusKm * 1000`; map response rows to `WorkerSearchResult`; throw `NetworkException` or `ServerException` on failure
    - _Requirements: 4.1–4.3, 4.7, 4.9; Design: SearchService_

  - [~] 5.6 Implement `lib/services/booking_service.dart`
    - Implement `createBooking(BookingInput)`: validate job description non-empty, preferred date ≥ today, check no existing pending/accepted booking for same customer+worker pair; insert into `bookings`; return `Booking`
    - Implement `updateBookingStatus({bookingId, newStatus, actorId})`: validate transition using `BookingStatus.isValidTransitionTo`; check worker has no `in_progress` booking when accepting; update row
    - Implement `getBookingsForWorker`, `getBookingsForCustomer` (ordered by `created_at DESC`), `getBookingById`, `cancelBooking`
    - Throw `BookingConflictException`, `ValidationException` with exact messages
    - _Requirements: 5.2–5.6, 6.3–6.8, 7.5, 7.6; Design: BookingService, Booking Status Transition Guard_

  - [~] 5.7 Implement `lib/services/rating_service.dart`
    - Implement `submitRating(RatingInput)`: validate score in [1,5], review ≤ 300 chars, booking status is `completed`, no existing rating for booking; insert into `ratings`; return `Rating`
    - Implement `getRatingsForWorker(String workerId)` and `getRatingForBooking(String bookingId)`
    - Throw `ValidationException` with exact messages for invalid score, long review, wrong booking status, duplicate rating
    - _Requirements: 8.2–8.7; Design: RatingService_

  - [~] 5.8 Implement `lib/services/realtime_service.dart`
    - Implement `subscribeToWorkerAvailability(List<String> workerIds)`: create Postgres Changes channel on `worker_profiles` UPDATE, filter by id list, emit `WorkerAvailabilityEvent`
    - Implement `subscribeToBookingChanges(String userId)`: create channel on `bookings` INSERT+UPDATE filtered by `worker_id` or `customer_id`, emit `BookingStatusEvent`
    - Implement `pauseAll()`, `resumeAll()`, `dispose()`
    - Add exponential backoff reconnect (1 s, 2 s, 4 s, max 30 s) on `CHANNEL_ERROR`/`TIMED_OUT`
    - _Requirements: 3.4, 6.2, 6.9, 9.1–9.7; Design: RealtimeService, Supabase Realtime Subscription Strategy_

  - [~] 5.9 Implement `lib/services/notification_service.dart`
    - Implement `initialize()`: call `FirebaseMessaging.instance` setup, register background handler
    - Implement `requestPermission()`: call `FirebaseMessaging.instance.requestPermission()` once per install
    - Implement `getFcmToken()`, `saveFcmToken(userId, token)`: upsert into `fcm_tokens`
    - Expose `onForegroundMessage` stream and `handleBackgroundMessage`
    - _Requirements: 10.1–10.5; Design: NotificationService, Push Notification Architecture_


- [ ] 6. Riverpod providers
  - [~] 6.1 Implement `lib/providers/auth_provider.dart`
    - `authStateProvider`: `@riverpod Stream<AuthState>` from `Supabase.instance.client.auth.onAuthStateChange`
    - `currentUserRoleProvider`: `@riverpod Future<UserRole?>` fetching role from `profiles` table; return `null` if no user
    - Wire `authServiceProvider` as a `Provider<AuthService>`
    - _Requirements: 1.5, 1.7, 1.8, 11.1, 11.2, 11.5, 11.8; Design: Riverpod Providers — auth_provider_

  - [~] 6.2 Implement `lib/providers/worker_provider.dart`
    - `workerProfileProvider(String workerId)`: `@riverpod Future<WorkerProfile?>`
    - `availabilityNotifierProvider(String workerId)`: `@riverpod class AvailabilityNotifier` with optimistic update and rollback on error
    - Wire `workerServiceProvider` as `Provider<WorkerService>`
    - _Requirements: 2.1–2.11, 3.1–3.3, 3.7; Design: Riverpod Providers — worker_provider_

  - [~] 6.3 Implement `lib/providers/search_provider.dart`
    - `SearchParams` freezed class with `skill`, `latitude`, `longitude`
    - `searchParamsNotifierProvider`: `@riverpod class SearchParamsNotifier` holding nullable `SearchParams`
    - `searchResultsProvider`: `@riverpod Future<List<WorkerSearchResult>>` watching params and calling `SearchService`
    - Wire `searchServiceProvider`
    - _Requirements: 4.1–4.10; Design: Riverpod Providers — search_provider_

  - [~] 6.4 Implement `lib/providers/booking_provider.dart`
    - `workerBookingsProvider(String workerId)`: `@riverpod Future<List<Booking>>`
    - `customerBookingsProvider(String customerId)`: `@riverpod Future<List<Booking>>`
    - `bookingActionNotifierProvider`: `@riverpod class BookingActionNotifier` for create/update/cancel actions
    - Wire `bookingServiceProvider`
    - _Requirements: 5.2–5.6, 6.1–6.8, 7.1–7.6; Design: Riverpod Providers — booking_provider_

  - [~] 6.5 Implement `lib/providers/rating_provider.dart`
    - `workerRatingsProvider(String workerId)`: `@riverpod Future<List<Rating>>`
    - `bookingRatingProvider(String bookingId)`: `@riverpod Future<Rating?>`
    - `ratingNotifierProvider`: `@riverpod class RatingNotifier` for submit action
    - Wire `ratingServiceProvider`
    - _Requirements: 8.1–8.7; Design: Riverpod Providers — rating_provider_

  - [~] 6.6 Implement `lib/providers/realtime_provider.dart`
    - `realtimeServiceProvider`: `@riverpod RealtimeService` singleton with `ref.onDispose`
    - `workerAvailabilityStreamProvider(List<String> workerIds)`: `@riverpod Stream<WorkerAvailabilityEvent>`
    - `bookingStatusStreamProvider(String userId)`: `@riverpod Stream<BookingStatusEvent>`
    - _Requirements: 3.4, 6.2, 9.1–9.7; Design: Riverpod Providers — realtime_provider_

  - [~] 6.7 Implement `lib/providers/notification_provider.dart`
    - `fcmTokenProvider`: `@riverpod Future<String?>` calling `NotificationService.getFcmToken()`
    - Wire `notificationServiceProvider`
    - _Requirements: 10.1–10.5; Design: Riverpod Providers — notification_provider_

  - [~] 6.8 Run code generation for all providers
    - Execute `flutter pub run build_runner build --delete-conflicting-outputs`
    - Verify all `*.g.dart` provider files are generated
    - _Requirements: all; Design: Riverpod Providers_


- [ ] 7. App entry point, routing, and shell
  - [~] 7.1 Implement `lib/main.dart` and `lib/app.dart`
    - In `main()`: call `WidgetsFlutterBinding.ensureInitialized()`, `await Firebase.initializeApp()`, `await Supabase.initialize(url, anonKey)`, then `runApp(ProviderScope(child: NammaKelsaApp()))`
    - In `app.dart`: `MaterialApp.router` consuming `appRouterProvider`; register `_AppLifecycleObserver` that calls `realtimeService.pauseAll()` on pause and `resumeAll()` + provider invalidation on resume
    - _Requirements: 1.8, 9.5, 9.6; Design: Architecture, App Lifecycle Integration_

  - [~] 7.2 Implement `lib/router/app_router.dart`
    - `appRouterProvider`: `@riverpod GoRouter` with `StatefulShellRoute.indexedStack` for Worker shell (Home/Bookings/Profile) and Customer shell (Search/Bookings/Profile)
    - Add `redirect` guard: unauthenticated → `/login`; post-login role-based redirect to `/worker/home` or `/customer/search`; unknown role → logout + error
    - Implement all routes per the Route Map Summary in the design
    - Handle Android back button: exit app on root tab screens, pop on non-root screens
    - _Requirements: 11.1–11.8; Design: GoRouter Routing Configuration_

  - [~] 7.3 Implement `WorkerShell` and `CustomerShell` scaffold widgets
    - Each is a `StatefulWidget` wrapping `StatefulNavigationShell` with a `BottomNavigationBar`
    - Worker tabs: Home (house icon), Bookings (calendar icon), Profile (person icon)
    - Customer tabs: Search (search icon), Bookings (calendar icon), Profile (person icon)
    - Show unread badge on Bookings tab when `unread_bookings` count > 0
    - _Requirements: 11.3, 11.4, 10.4; Design: WorkerShell / CustomerShell_


- [ ] 8. Auth screens and shared widgets
  - [~] 8.1 Implement `lib/features/auth/widgets/auth_form_field.dart` and `role_selector.dart`
    - `AuthFormField`: reusable `TextFormField` with label, obscure toggle for password, error display
    - `RoleSelector`: segmented control toggling between Worker and Customer
    - _Requirements: 1.1, 1.2; Design: Screens — RegisterScreen_

  - [~] 8.2 Implement `lib/features/auth/screens/login_screen.dart`
    - `ConsumerWidget` with email + password `AuthFormField`s, "Login" `ElevatedButton`, "Register" `TextButton`
    - On submit: call `authServiceProvider.login()`; show `DelayedLoadingOverlay` (300 ms threshold); on success navigate to role-specific home; on error show `ErrorBanner`
    - _Requirements: 1.5, 1.6, 11.1, 11.2, 12.3, 12.4; Design: Screens — LoginScreen_

  - [~] 8.3 Implement `lib/features/auth/screens/register_screen.dart`
    - `ConsumerStatefulWidget` with full name, email, password, phone fields and `RoleSelector`
    - On submit: validate all fields client-side first; call `authServiceProvider.register()`; show loading overlay; on success navigate to role home; on error show `ErrorBanner` with specific field errors
    - _Requirements: 1.1–1.10, 12.3, 12.4; Design: Screens — RegisterScreen_

  - [~] 8.4 Implement `lib/core/widgets/delayed_loading_overlay.dart` and `error_banner.dart`
    - `DelayedLoadingOverlay`: shows `CircularProgressIndicator` only after 300 ms of `isLoading == true`; dismisses immediately when loading ends
    - `ErrorBanner`: displays error string in a styled container; dismissible
    - _Requirements: 12.3, 12.4, 12.5; Design: Loading Indicator Strategy_


- [ ] 9. Worker screens and widgets
  - [~] 9.1 Implement `lib/features/worker/widgets/availability_toggle.dart`
    - `ConsumerWidget` with a `Switch` and `Text` label showing "Available" or "Unavailable"
    - On toggle: call `availabilityNotifierProvider.toggle()`; apply optimistic UI update; revert and show error on failure
    - _Requirements: 3.1–3.3, 3.7; Design: WorkerHomeScreen, AvailabilityToggle widget_

  - [~] 9.2 Implement `lib/features/worker/screens/worker_home_screen.dart`
    - `ConsumerWidget` with `AppBar "Namma Kelsa"`, `AvailabilityToggle`, and pending-requests badge count
    - Watch `workerBookingsProvider` to count `pending` bookings
    - _Requirements: 3.7, 6.1; Design: WorkerHomeScreen_

  - [~] 9.3 Implement `lib/features/worker/widgets/booking_request_card.dart`
    - Display customer name + avatar, job description (truncated to 50 chars + ellipsis), preferred date/time, `BookingStatusBadge`
    - Show action buttons based on current status: Accept/Decline for `pending`; Start for `accepted`; Finish for `in_progress`
    - On action: call `bookingActionNotifierProvider.updateStatus()`; show loading; show error on failure
    - _Requirements: 6.1–6.8; Design: WorkerBookingsScreen, BookingRequestCard_

  - [~] 9.4 Implement `lib/features/worker/screens/worker_bookings_screen.dart`
    - `ConsumerWidget` with `RefreshIndicator` wrapping `ListView.builder` of `BookingRequestCard`s
    - Watch `workerBookingsProvider` and `bookingStatusStreamProvider` for realtime updates
    - _Requirements: 6.1, 6.2, 9.3, 9.4; Design: WorkerBookingsScreen_

  - [~] 9.5 Implement `lib/features/profile/widgets/profile_photo_picker.dart`
    - `ConsumerStatefulWidget` showing current photo or placeholder; tap opens `ImagePicker`; on pick call `storageServiceProvider.uploadProfilePhoto()`; show loading; show error on invalid type/size
    - _Requirements: 2.5–2.8; Design: ProfilePhotoPickerWidget_

  - [~] 9.6 Implement `lib/features/worker/screens/worker_profile_edit_screen.dart`
    - Form with full name, phone, bio (max 500 chars counter), skill multi-select chips, hourly rate field, city field, `ProfilePhotoPicker`
    - On submit: validate all fields; call `workerServiceProvider.createOrUpdateProfile()`; show loading; on success pop; on error show `ErrorBanner`
    - _Requirements: 2.1–2.11; Design: WorkerProfileEditScreen_


- [ ] 10. Customer screens and widgets
  - [~] 10.1 Implement `lib/features/customer/widgets/skill_filter_chip.dart`
    - Horizontally scrollable row of `FilterChip`s for each `SkillCategory`; single-select; selected chip highlighted
    - _Requirements: 4.1; Design: CustomerHomeScreen_

  - [~] 10.2 Implement `lib/features/customer/screens/customer_home_screen.dart`
    - `ConsumerWidget` with `AppBar "Find a Worker"`, `SkillFilterChip` row, "Search Nearby" `ElevatedButton`
    - On search: call `locationServiceProvider.getCurrentLocation()` with 10 s timeout; on success update `searchParamsNotifierProvider` and navigate to `/customer/search/results`; on `LocationTimeoutException` show error and abort
    - _Requirements: 4.1, 4.4, 4.5; Design: CustomerHomeScreen_

  - [~] 10.3 Implement `lib/features/customer/widgets/worker_search_card.dart`
    - Display `CircleAvatar` (photo or placeholder), worker name, skill chips, star rating (1 decimal), hourly rate (2 decimal, ₹ prefix), distance (1 decimal, "km away"), `AvailabilityDot` (green/grey)
    - _Requirements: 4.6; Design: WorkerSearchCard_

  - [~] 10.4 Implement `lib/features/customer/screens/search_results_screen.dart`
    - `ConsumerWidget` watching `searchResultsProvider`; show `DelayedLoadingOverlay` while loading; show "No workers found" message when empty; show `RealtimeStatusBanner` when subscription dropped
    - Watch `workerAvailabilityStreamProvider` to update `AvailabilityDot` in real time
    - Show error + retry button on `NetworkException` or 15 s timeout
    - _Requirements: 4.1–4.10, 9.1, 9.2, 9.7; Design: SearchResultsScreen_

  - [~] 10.5 Implement `lib/features/customer/widgets/booking_form.dart`
    - `TextFormField` for job description (max 300 chars), `DatePicker` (min today), `TimePicker`, "Book Now" `ElevatedButton`
    - On submit: validate fields; call `bookingActionNotifierProvider.createBooking()`; show loading; on success show confirmation snackbar; on error show `ErrorBanner`
    - _Requirements: 5.2–5.6; Design: BookingForm widget_

  - [~] 10.6 Implement `lib/features/customer/screens/worker_detail_screen.dart`
    - `ConsumerWidget` showing full profile: hero photo, bio, skill chips, rate/rating/bookings row, reviews list, `BookingForm`
    - Fetch `workerProfileProvider(workerId)` and `workerRatingsProvider(workerId)`
    - _Requirements: 5.1, 5.2; Design: WorkerDetailScreen_

  - [~] 10.7 Implement `lib/features/customer/screens/customer_bookings_screen.dart`
    - `ConsumerWidget` with `RefreshIndicator` wrapping `ListView.builder` of booking cards
    - Watch `customerBookingsProvider` and `bookingStatusStreamProvider` for realtime updates; show status update within 3 s or display "Booking status could not be refreshed" message
    - _Requirements: 7.1–7.3, 9.3, 9.4; Design: CustomerBookingsScreen_


- [ ] 11. Shared screens and widgets
  - [~] 11.1 Implement `lib/features/booking/widgets/booking_status_badge.dart`
    - Coloured chip widget mapping each `BookingStatus` to a distinct colour and label string
    - _Requirements: 6.1, 7.1; Design: BookingStatusBadge_

  - [~] 11.2 Implement `lib/features/booking/widgets/rating_prompt_card.dart`
    - Visible only when booking `status == completed`, no existing rating, and days since completion ≤ 30
    - Contains `StarRatingInput` (1–5 tap), optional review `TextFormField` (max 300 chars), "Submit Rating" button
    - On submit: call `ratingNotifierProvider.submit()`; show loading; on success hide prompt; on error show `ErrorBanner`
    - _Requirements: 8.1–8.7; Design: RatingPromptCard_

  - [~] 11.3 Implement `lib/features/booking/screens/booking_detail_screen.dart`
    - `ConsumerWidget` fetching `bookingById` and `bookingRatingProvider`
    - Show large `BookingStatusBadge`, worker info, job description, preferred date/time
    - Show worker phone number only when `status == accepted`
    - Show "Cancel" button only for customer when `status == pending`; on cancel call `bookingActionNotifierProvider.cancelBooking()`
    - Show `RatingPromptCard` for customer when conditions met
    - _Requirements: 5.1, 7.4, 7.5, 7.6, 8.1; Design: BookingDetailScreen_

  - [~] 11.4 Implement `lib/features/profile/screens/profile_screen.dart`
    - `ConsumerWidget` showing `CircleAvatar`, full name, email, phone
    - "Edit Profile" button visible only for workers → navigate to `/worker/profile/edit`
    - "Logout" button calls `authServiceProvider.logout()` → navigate to `/login`
    - _Requirements: 1.7, 11.3, 11.4; Design: ProfileScreen_

  - [~] 11.5 Implement `lib/core/widgets/realtime_status_banner.dart`
    - Banner widget shown when `RealtimeService` emits a subscription error; displays "Live updates unavailable" message; auto-hides when subscription recovers
    - _Requirements: 9.7; Design: Subscription Error Handling_


- [~] 12. Checkpoint — core feature complete
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 13. Realtime integration
  - [~] 13.1 Wire realtime availability updates into `SearchResultsScreen`
    - On screen `initState`/`build`: watch `workerAvailabilityStreamProvider(workerIds)` where `workerIds` comes from current search results
    - On each `WorkerAvailabilityEvent`: update the corresponding `WorkerSearchCard`'s `AvailabilityDot` in-place without full list rebuild
    - _Requirements: 9.1, 9.2; Design: Supabase Realtime Subscription Strategy_

  - [~] 13.2 Wire realtime booking status updates into `WorkerBookingsScreen` and `CustomerBookingsScreen`
    - Watch `bookingStatusStreamProvider(userId)` on both screens
    - On each `BookingStatusEvent`: invalidate `workerBookingsProvider` / `customerBookingsProvider` to trigger re-fetch; update UI within 3 s
    - _Requirements: 6.2, 7.2, 9.3, 9.4; Design: Supabase Realtime Subscription Strategy_

  - [~] 13.3 Implement app lifecycle pause/resume for realtime subscriptions
    - In `_AppLifecycleObserver.didChangeAppLifecycleState`: call `realtimeService.pauseAll()` on `paused`; call `realtimeService.resumeAll()` and invalidate `searchResultsProvider`, `workerBookingsProvider`, `customerBookingsProvider` on `resumed`
    - _Requirements: 9.5, 9.6; Design: App Lifecycle Integration_

- [ ] 14. Push notification integration
  - [~] 14.1 Implement FCM token registration flow
    - After successful login/session restore: call `notificationService.requestPermission()` once (guard with `SharedPreferences` flag); call `notificationService.getFcmToken()` and `saveFcmToken(userId, token)`
    - _Requirements: 10.1; Design: FCM Integration_

  - [~] 14.2 Implement foreground notification handling
    - Listen to `notificationService.onForegroundMessage`; display in-app snackbar with notification title and body; on tap navigate to relevant `BookingDetailScreen`
    - _Requirements: 10.2, 10.3; Design: Notification Payload Format_

  - [~] 14.3 Implement background and terminated notification handling
    - Register `FirebaseMessaging.onBackgroundMessage` handler in `main.dart`
    - On notification tap from background/terminated: use `getInitialMessage()` / `onMessageOpenedApp` to navigate to `BookingDetailScreen`
    - _Requirements: 10.2, 10.3; Design: Push Notification Architecture_

  - [~] 14.4 Implement denied-permission fallback with local unread badge
    - Create `unread_bookings` SQLite table via `sqflite`; increment count when a booking event arrives and permission is denied
    - Show `Badge` widget on Bookings `BottomNavigationBarItem` when count > 0; clear on screen open
    - _Requirements: 10.4, 10.5; Design: Denied Permission Fallback_


- [ ] 15. Property-based tests
  - [~] 15.1 Set up property-based test infrastructure
    - Add `propcheck` import to `test/` directory; create `test/helpers/generators.dart` with Dart generators for valid/invalid emails, passwords, phone numbers, skill lists, hourly rates, booking inputs, rating inputs
    - _Requirements: all; Design: Testing Strategy — Property-Based Tests_

  - [ ]* 15.2 Write property test for Property 1: Valid Registration Inputs Are Accepted
    - Generate random valid (email, password ≥8 chars, fullName 1–100 chars, phone matching `^\+?[0-9]{7,15}$`, role) tuples; assert `AuthService.register()` succeeds
    - **Property 1: Valid Registration Inputs Are Accepted**
    - **Validates: Requirements 1.2**

  - [ ]* 15.3 Write property test for Property 2: Password Length Validation
    - Generate strings of length < 8; assert `validatePassword()` returns error; generate strings of length ≥ 8; assert it returns null
    - **Property 2: Password Length Validation**
    - **Validates: Requirements 1.4**

  - [ ]* 15.4 Write property test for Property 3: Missing Registration Fields Are Identified
    - Generate registration inputs with one or more required fields set to empty string; assert error identifies each missing field
    - **Property 3: Missing Registration Fields Are Identified**
    - **Validates: Requirements 1.9**

  - [ ]* 15.5 Write property test for Property 4: Invalid Phone Numbers Are Rejected
    - Generate strings that do NOT match `^\+?[0-9]{7,15}$`; assert `validatePhone()` returns error for both `AuthService` and `WorkerService` paths
    - **Property 4: Invalid Phone Numbers Are Rejected**
    - **Validates: Requirements 1.10, 2.10**

  - [ ]* 15.6 Write property test for Property 5: Worker Profile Round-Trip
    - Generate valid `WorkerProfileInput`; call `createOrUpdateProfile` then `getProfile`; assert all fields match
    - **Property 5: Worker Profile Round-Trip**
    - **Validates: Requirements 2.2, 2.9**

  - [ ]* 15.7 Write property test for Property 6: Hourly Rate Boundary Validation
    - Generate values < 1 and > 99999; assert `validateHourlyRate()` returns error; generate values in [1, 99999]; assert it returns null
    - **Property 6: Hourly Rate Boundary Validation**
    - **Validates: Requirements 2.4**

  - [ ]* 15.8 Write property test for Property 7: Profile Photo MIME Type Validation
    - Generate file paths with non-JPEG/PNG MIME types; assert `StorageService.uploadProfilePhoto()` throws `StorageException("Only JPEG and PNG images are supported.")`
    - **Property 7: Profile Photo MIME Type Validation**
    - **Validates: Requirements 2.7**

  - [ ]* 15.9 Write property test for Property 8: Profile Photo Size Validation
    - Generate file sizes > 5,242,880 bytes; assert rejection; generate sizes ≤ 5 MB with valid MIME; assert pass
    - **Property 8: Profile Photo Size Validation**
    - **Validates: Requirements 2.8**

  - [ ]* 15.10 Write property test for Property 9: Profile Photo URL Round-Trip
    - For any valid image upload, assert returned `photoUrl` is non-empty and contains `profile-photos` bucket path
    - **Property 9: Profile Photo URL Round-Trip**
    - **Validates: Requirements 2.6**

  - [ ]* 15.11 Write property test for Property 10: Profile Upsert Idempotence
    - Call `createOrUpdateProfile` twice with same `userId`; assert exactly one row in `worker_profiles` and data reflects second call
    - **Property 10: Profile Upsert Idempotence**
    - **Validates: Requirements 2.11**

  - [ ]* 15.12 Write property test for Property 11: Availability Filter Correctness
    - For workers with `is_available = false`: assert they never appear in search results; for `is_available = true` with matching skill and within radius: assert they appear
    - **Property 11: Availability Filter Correctness**
    - **Validates: Requirements 3.5, 3.6, 4.3**

  - [ ]* 15.13 Write property test for Property 12: Search Results Ordered by Ascending Distance
    - For any search result list, assert `results[i].distanceKm ≤ results[i+1].distanceKm` for all i
    - **Property 12: Search Results Ordered by Ascending Distance**
    - **Validates: Requirements 4.1, 4.2**

  - [ ]* 15.14 Write property test for Property 13: Search Radius Enforcement
    - Generate worker locations > 50 km from search point; assert they never appear in results
    - **Property 13: Search Radius Enforcement**
    - **Validates: Requirements 4.7**

  - [ ]* 15.15 Write property test for Property 14: Search Result Count Limit
    - Seed > 20 matching workers; assert result count == 20 and they are the 20 nearest
    - **Property 14: Search Result Count Limit**
    - **Validates: Requirements 4.9**

  - [ ]* 15.16 Write property test for Property 15: Search Result Display Fields
    - For any `WorkerSearchResult`, pump `WorkerSearchCard` widget; assert name, skill tag, rating (1 decimal), rate (2 decimal), distance (1 decimal) are all present in widget tree
    - **Property 15: Search Result Display Fields**
    - **Validates: Requirements 4.6**

  - [ ]* 15.17 Write property test for Property 16: Worker Detail Screen Completeness
    - For any `WorkerProfile` + `List<Rating>`, pump `WorkerDetailScreen`; assert all required fields rendered
    - **Property 16: Worker Detail Screen Completeness**
    - **Validates: Requirements 5.1**

  - [ ]* 15.18 Write property test for Property 17: Booking Creation Round-Trip
    - Generate valid `BookingInput`; call `createBooking`; assert returned `Booking.status == pending` and all input fields preserved
    - **Property 17: Booking Creation Round-Trip**
    - **Validates: Requirements 5.2**

  - [ ]* 15.19 Write property test for Property 18: Past Date Booking Rejection
    - Generate `preferredDate` values strictly before today; assert `BookingService.createBooking()` throws with "Preferred date must be today or a future date."
    - **Property 18: Past Date Booking Rejection**
    - **Validates: Requirements 5.5**

  - [ ]* 15.20 Write property test for Property 19: Valid Booking Status Transitions
    - For each valid (from, to) pair in `{pending→accepted, pending→cancelled, accepted→inProgress, accepted→cancelled, inProgress→completed}`: assert `updateBookingStatus` succeeds and booking status equals `to`
    - **Property 19: Valid Booking Status Transitions**
    - **Validates: Requirements 6.3, 6.4, 6.5, 6.6, 7.5**

  - [ ]* 15.21 Write property test for Property 20: Invalid Booking Status Transitions Are Rejected
    - For all (from, to) pairs NOT in the valid set: assert `updateBookingStatus` throws with invalid-transition error
    - **Property 20: Invalid Booking Status Transitions Are Rejected**
    - **Validates: Requirements 6.8, 7.6**

  - [ ]* 15.22 Write property test for Property 21: Bookings List Sorted by Creation Date Descending
    - For any list of bookings returned by `getBookingsForWorker` or `getBookingsForCustomer`: assert `bookings[i].createdAt ≥ bookings[i+1].createdAt` for all i
    - **Property 21: Bookings List Sorted by Creation Date Descending**
    - **Validates: Requirements 6.1**

  - [ ]* 15.23 Write property test for Property 22: Customer Booking List Display Fields
    - For any list of customer bookings, pump `CustomerBookingsScreen`; assert each item shows status, preferred date, worker name, worker photo/placeholder
    - **Property 22: Customer Booking List Display Fields**
    - **Validates: Requirements 7.1**

  - [ ]* 15.24 Write property test for Property 23: Rating Prompt Visibility Rule
    - For completed bookings with no rating and ≤ 30 days elapsed: assert `RatingPromptCard` is visible; for rated or > 30 days: assert it is not visible
    - **Property 23: Rating Prompt Visibility Rule**
    - **Validates: Requirements 8.1**

  - [ ]* 15.25 Write property test for Property 24: Rating Submission Round-Trip
    - Generate valid `RatingInput`; call `submitRating` then `getRatingForBooking`; assert all fields match
    - **Property 24: Rating Submission Round-Trip**
    - **Validates: Requirements 8.2**

  - [ ]* 15.26 Write property test for Property 25: Rating Submission Idempotence (Uniqueness)
    - Submit a rating for a booking; attempt second submission; assert second call is rejected with duplicate-rating error
    - **Property 25: Rating Submission Idempotence (Uniqueness)**
    - **Validates: Requirements 8.3**

  - [ ]* 15.27 Write property test for Property 26: Rating Only for Completed Bookings
    - For bookings in `{pending, accepted, inProgress, cancelled}`: assert `submitRating` is rejected with "ratings can only be submitted for completed bookings"
    - **Property 26: Rating Only for Completed Bookings**
    - **Validates: Requirements 8.4**

  - [ ]* 15.28 Write property test for Property 27: Average Rating Arithmetic Correctness
    - Generate sequences of n scores; assert `worker_profiles.average_rating == round(mean(scores), 2)` after all submissions
    - **Property 27: Average Rating Arithmetic Correctness**
    - **Validates: Requirements 8.5, 8.6**

  - [ ]* 15.29 Write property test for Property 28: Invalid Rating Score Rejection
    - Generate integer scores < 1 and > 5; assert rejection; generate review texts > 300 chars; assert rejection
    - **Property 28: Invalid Rating Score Rejection**
    - **Validates: Requirements 8.7**


- [ ] 16. Widget tests
  - [ ]* 16.1 Write widget tests for `AvailabilityToggle`
    - Test: renders "Available" label when `isAvailable = true`; renders "Unavailable" when false; calls `toggle()` on tap; reverts and shows error when toggle fails
    - _Requirements: 3.7; Design: Testing Strategy — Widget Tests_

  - [ ]* 16.2 Write widget tests for `BookingRequestCard`
    - Test: renders customer name, truncated job description, preferred date/time, status badge; Accept/Decline buttons visible for `pending`; Start visible for `accepted`; Finish visible for `in_progress`; callbacks fire correctly
    - _Requirements: 6.1–6.6; Design: Testing Strategy — Widget Tests_

  - [ ]* 16.3 Write widget tests for `WorkerSearchCard`
    - Test: displays distance rounded to 1 decimal, rating rounded to 1 decimal, hourly rate rounded to 2 decimal with ₹ prefix; `AvailabilityDot` is green when available, grey when not
    - _Requirements: 4.6; Design: Testing Strategy — Widget Tests_

  - [ ]* 16.4 Write widget tests for `RatingPromptCard`
    - Test: visible for completed unrated booking within 30 days; hidden for rated booking; hidden for booking > 30 days past completion; hidden for non-completed booking; submit button calls `ratingNotifier.submit()`
    - _Requirements: 8.1; Design: Testing Strategy — Widget Tests_

  - [ ]* 16.5 Write widget tests for `DelayedLoadingOverlay`
    - Test: no indicator shown when operation completes in < 300 ms; indicator shown after 300 ms; indicator dismissed on completion
    - _Requirements: 12.3, 12.4, 12.5; Design: Loading Indicator Strategy_

- [~] 17. Final checkpoint — Ensure all tests pass
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for a faster MVP
- Each task references specific requirements for traceability
- Checkpoints (tasks 12 and 17) ensure incremental validation
- Property tests (task 15) validate the 28 correctness properties from the design document
- Widget tests (task 16) validate UI behaviour for key interactive components
- All code generation steps (tasks 4.8, 6.8) must be re-run after any model or provider change
- The Supabase Edge Function `send-notification` (FCM trigger) is a backend deployment artifact; its SQL trigger wiring is covered in task 2.7 but the Edge Function code itself should be deployed separately via the Supabase CLI


## Task Dependency Graph

```json
{
  "waves": [
    {
      "id": 0,
      "tasks": ["1.1", "1.2", "1.3"]
    },
    {
      "id": 1,
      "tasks": ["2.1", "2.2", "2.3", "2.4", "2.5", "3.1", "3.2", "3.3", "3.4", "3.5"]
    },
    {
      "id": 2,
      "tasks": ["2.6", "2.7", "2.8", "4.1"]
    },
    {
      "id": 3,
      "tasks": ["4.2", "4.3", "4.4", "4.5", "4.6", "4.7"]
    },
    {
      "id": 4,
      "tasks": ["4.8"]
    },
    {
      "id": 5,
      "tasks": ["5.1", "5.3", "5.4"]
    },
    {
      "id": 6,
      "tasks": ["5.2", "5.5"]
    },
    {
      "id": 7,
      "tasks": ["5.6", "5.7"]
    },
    {
      "id": 8,
      "tasks": ["5.8", "5.9"]
    },
    {
      "id": 9,
      "tasks": ["6.1", "6.2", "6.3", "6.4", "6.5", "6.6", "6.7"]
    },
    {
      "id": 10,
      "tasks": ["6.8"]
    },
    {
      "id": 11,
      "tasks": ["7.1", "7.2", "7.3", "8.4"]
    },
    {
      "id": 12,
      "tasks": ["8.1", "8.2", "8.3"]
    },
    {
      "id": 13,
      "tasks": ["9.1", "9.5", "10.1", "11.1", "11.5"]
    },
    {
      "id": 14,
      "tasks": ["9.2", "9.3", "10.2", "10.3", "11.4"]
    },
    {
      "id": 15,
      "tasks": ["9.4", "9.6", "10.4", "10.5", "11.2"]
    },
    {
      "id": 16,
      "tasks": ["10.6", "10.7", "11.3"]
    },
    {
      "id": 17,
      "tasks": ["13.1", "13.2", "13.3"]
    },
    {
      "id": 18,
      "tasks": ["14.1", "14.2", "14.3", "14.4"]
    },
    {
      "id": 19,
      "tasks": ["15.1"]
    },
    {
      "id": 20,
      "tasks": ["15.2", "15.3", "15.4", "15.5", "15.7", "15.8", "15.9"]
    },
    {
      "id": 21,
      "tasks": ["15.6", "15.10", "15.11", "15.12", "15.13", "15.14", "15.15"]
    },
    {
      "id": 22,
      "tasks": ["15.16", "15.17", "15.18", "15.19", "15.20", "15.21", "15.22"]
    },
    {
      "id": 23,
      "tasks": ["15.23", "15.24", "15.25", "15.26", "15.27", "15.28", "15.29"]
    },
    {
      "id": 24,
      "tasks": ["16.1", "16.2", "16.3", "16.4", "16.5"]
    }
  ]
}
```
