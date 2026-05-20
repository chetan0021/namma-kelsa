# Requirements Document

## Introduction

Namma-Kelsa is an Android Flutter application that operates as a labor marketplace connecting daily-wage workers with customers. Workers can create profiles, upload photos, toggle their availability, and receive booking requests. Customers can search for workers by skill and proximity, book a worker, and submit ratings after job completion. The app uses Supabase (PostgreSQL) as the backend and supports real-time availability updates via Supabase Realtime.

---

## Glossary

- **App**: The Namma-Kelsa Flutter Android application.
- **Worker**: A registered user who offers daily-wage labor services and can be booked by customers.
- **Customer**: A registered user who searches for and books workers.
- **Booking**: A confirmed engagement between a Customer and a Worker for a specific job.
- **Skill**: A labor category (e.g., plumber, electrician, carpenter, painter, cleaner) that a Worker lists on their profile.
- **Availability**: A boolean flag on a Worker's profile indicating whether the Worker is currently open to receiving bookings.
- **Rating**: A numeric score (1–5) and optional text review submitted by a Customer after a Booking is completed.
- **Supabase**: The backend-as-a-service platform providing PostgreSQL database, authentication, storage, and real-time subscriptions.
- **Auth_Service**: The application component responsible for user registration, login, logout, and session management via Supabase Auth.
- **Worker_Service**: The application component responsible for worker profile CRUD, availability toggling, and skill management.
- **Booking_Service**: The application component responsible for creating, updating, and retrieving bookings.
- **Rating_Service**: The application component responsible for submitting and retrieving ratings.
- **Search_Service**: The application component responsible for querying workers by skill and geographic distance.
- **Realtime_Service**: The application component responsible for subscribing to and broadcasting real-time availability changes via Supabase Realtime.
- **Storage_Service**: The application component responsible for uploading and retrieving worker profile photos via Supabase Storage.
- **Location_Service**: The application component responsible for obtaining the device's current GPS coordinates.
- **Provider**: A Flutter state-management unit (using Riverpod or Provider package) that holds and exposes reactive application state.
- **PostGIS**: The PostgreSQL spatial extension used to store and query geographic coordinates.

---

## Requirements

### Requirement 1: User Registration and Authentication

**User Story:** As a new user, I want to register an account and choose my role (Worker or Customer), so that I can access the features relevant to my role.

#### Acceptance Criteria

1. THE Auth_Service SHALL support two user roles: Worker and Customer, selected at registration time.
2. WHEN a user submits a registration form with a valid email (RFC 5322 format with @ and domain), password (minimum 8 characters), full name (1–100 characters), phone number (7–15 digits, optional leading +), and role, THE Auth_Service SHALL create a new account in Supabase Auth and insert a corresponding profile record in the database.
3. IF a user submits a registration form with an email that is already registered, THEN THE Auth_Service SHALL return an error message stating "Email already in use."
4. IF a user submits a registration form with a password shorter than 8 characters, THEN THE Auth_Service SHALL return an error message stating "Password must be at least 8 characters."
5. WHEN a user submits a non-empty email and password as login credentials, THE Auth_Service SHALL authenticate the user and establish a session, then navigate the user to their role-specific home screen.
6. IF a user submits incorrect login credentials, THEN THE Auth_Service SHALL return an error message stating "Invalid email or password."
7. WHEN a logged-in user requests logout, THE Auth_Service SHALL invalidate the session and navigate the user directly to the login screen, regardless of the user's current navigation position.
8. WHEN the App is launched and a local session token exists, THE Auth_Service SHALL restore the session and navigate the user to their role-specific home screen without requiring re-login, regardless of server-side token validity at launch time.
9. IF any required registration field (email, password, full name, phone number, or role) is missing or empty, THEN THE Auth_Service SHALL return an error identifying which fields are required.
10. IF a user submits a phone number that does not match the accepted format (7–15 digits, optional leading +), THEN THE Auth_Service SHALL return an error indicating the invalid phone number format.

---

### Requirement 2: Worker Profile Management

**User Story:** As a Worker, I want to create and manage my profile with my skills, bio, and photo, so that customers can find and evaluate me.

#### Acceptance Criteria

1. THE Worker_Service SHALL allow a Worker to create a profile containing: full name, phone number, profile photo, bio (maximum 500 characters), list of skills (one or more from a predefined set), hourly rate (in INR), and city/area.
2. WHEN a Worker submits a profile creation or update form where all field validations pass, THE Worker_Service SHALL persist the profile data to the Supabase database and return a success confirmation.
3. IF a Worker submits a profile form without selecting at least one skill, THEN THE Worker_Service SHALL return an error message stating "Please select at least one skill."
4. IF a Worker submits a profile form with an hourly rate less than 1 INR or greater than 99,999 INR, THEN THE Worker_Service SHALL return an error message stating "Hourly rate must be between 1 and 99,999 INR."
5. WHEN a Worker uploads a profile photo, THE Storage_Service SHALL upload the image to Supabase Storage.
6. WHEN the Storage_Service successfully uploads a profile photo, THE Worker_Service SHALL store the resulting public URL in the Worker's profile.
7. IF a Worker uploads a file that is not a JPEG or PNG image, THEN THE Storage_Service SHALL return an error message stating "Only JPEG and PNG images are supported."
8. IF a Worker uploads an image larger than 5 MB, THEN THE Storage_Service SHALL return an error message stating "Image size must not exceed 5 MB."
9. WHEN a Worker submits a profile update form where all field validations pass, THE Worker_Service SHALL update the Worker's profile in the Supabase database and return a success confirmation.
10. IF a Worker submits a phone number that does not match the accepted format (7–15 digits, optional leading +), THEN THE Worker_Service SHALL return an error indicating the invalid phone number format.
11. IF a Worker attempts to create a profile when a profile already exists for their account, THEN THE Worker_Service SHALL update the existing profile rather than creating a duplicate record.

---

### Requirement 3: Worker Availability Toggle

**User Story:** As a Worker, I want to toggle my availability on or off instantly, so that customers only see me when I am ready to accept work.

#### Acceptance Criteria

1. THE Worker_Service SHALL expose a toggle action, accessible only to the authenticated Worker, that switches the Worker's availability between `available` (true) and `unavailable` (false).
2. WHEN an authenticated Worker triggers the toggle action, THE Worker_Service SHALL update the availability field in the Supabase database within 2 seconds and reflect the persisted database value in the UI.
3. IF the Worker_Service fails to update the availability field in the Supabase database, THEN THE App SHALL display an error message and revert the toggle control to the Worker's last known persisted availability state.
4. WHEN a Worker's availability is updated in the database, THE Realtime_Service SHALL broadcast the change to all connected clients subscribed to that Worker's availability channel within 3 seconds of the database update.
5. WHILE a Worker's availability is set to `unavailable`, THE Search_Service SHALL exclude that Worker from all search results.
6. WHILE a Worker's availability is set to `available`, THE Search_Service SHALL include that Worker in results before applying skill and distance filters.
7. THE App SHALL display the Worker's current availability status on the Worker's home screen using a toggle control with a visible label indicating the current state (e.g., "Available" or "Unavailable").

---

### Requirement 4: Customer Worker Search

**User Story:** As a Customer, I want to search for available workers by skill and distance from my location, so that I can find the right person nearby.

#### Acceptance Criteria

1. WHEN a Customer initiates a search with a selected skill and their current GPS coordinates, THE Search_Service SHALL return a list of available Workers who possess that skill, ordered by ascending distance from the Customer's location.
2. THE Search_Service SHALL calculate distance between the Customer's GPS coordinates and each Worker's stored coordinates and use that distance to order results.
3. THE Search_Service SHALL return only Workers whose availability is `true` at the time of the query.
4. IF the Location_Service does not obtain GPS coordinates within 10 seconds of the search being initiated, THEN THE App SHALL display an error message indicating that location could not be determined and prompt the user to enable GPS, and abort the search request.
5. IF no Workers match the search criteria, THEN THE App SHALL display a message indicating no available workers were found for the selected skill in the area.
6. THE App SHALL display each search result with: Worker name, profile photo, skill tags, average rating on a 1.0–5.0 scale (rounded to one decimal place), hourly rate (in INR, rounded to two decimal places), and distance from the Customer (in kilometres, rounded to one decimal place).
7. THE Search_Service SHALL support a maximum search radius of 50 kilometres.
8. WHEN a Customer selects a Worker from the search results, THE App SHALL navigate to that Worker's detailed profile screen.
9. IF the Search_Service returns more than 20 Workers matching the criteria, THE App SHALL display only the 20 nearest Workers.
10. IF the Search_Service does not return a response within 15 seconds, THEN THE App SHALL display an error message and offer the user a retry option.

---

### Requirement 5: Worker Detail and Booking

**User Story:** As a Customer, I want to view a worker's full profile and book them for a job, so that I can hire the right person with confidence.

#### Acceptance Criteria

1. THE App SHALL display a Worker detail screen containing: full name, profile photo, bio, skill list, hourly rate, average rating (out of 5), total number of completed bookings, and all submitted reviews.
2. WHEN a Customer submits a booking request with a job description (maximum 300 characters), preferred date, and preferred start time, THE Booking_Service SHALL create a new Booking record with status `pending` and send an in-app notification to the Worker.
3. IF a Customer attempts to book a Worker whose availability is `false` at the time of submission, THEN THE Booking_Service SHALL return an error message stating "This worker is currently unavailable."
4. IF a Customer submits a booking request with an empty job description, THEN THE Booking_Service SHALL return an error message stating "Job description is required."
5. IF a Customer submits a booking request with a preferred date in the past, THEN THE Booking_Service SHALL return an error message stating "Preferred date must be today or a future date."
6. IF a Customer attempts to create a new Booking with a Worker when the Customer already has an existing Booking with that Worker in `pending` or `accepted` status, THEN THE Booking_Service SHALL return an error message stating "You already have an active booking with this worker."

---

### Requirement 6: Booking Management for Workers

**User Story:** As a Worker, I want to view and respond to incoming booking requests, so that I can accept or decline jobs efficiently.

#### Acceptance Criteria

1. THE App SHALL display a bookings list screen for Workers showing all bookings with statuses: `pending`, `accepted`, `in_progress`, `completed`, and `cancelled`, sorted by creation date descending.
2. WHEN a new Booking with status `pending` is created for a Worker and the Worker's app session is active, THE Realtime_Service SHALL deliver a real-time notification to the Worker's app session within 3 seconds.
3. WHEN a Worker accepts a `pending` Booking, THE Booking_Service SHALL update the Booking status to `accepted`.
4. WHEN a Worker declines a `pending` Booking, THE Booking_Service SHALL update the Booking status to `cancelled`.
5. WHEN a Worker marks an `accepted` Booking as started, THE Booking_Service SHALL update the Booking status to `in_progress`.
6. WHEN a Worker marks an `in_progress` Booking as finished, THE Booking_Service SHALL update the Booking status to `completed`.
7. IF a Worker attempts to accept a `pending` Booking while the Worker already has an existing Booking with status `in_progress`, THEN THE Booking_Service SHALL reject the request and return an error indicating the Worker has an active job in progress.
8. IF a Worker attempts a status transition that is not permitted (e.g., accepting an `accepted` booking, or finishing a `pending` booking), THEN THE Booking_Service SHALL reject the request and return an error indicating the transition is invalid.
9. WHEN a Worker's app session is inactive at the time a new `pending` Booking is created, THE Realtime_Service SHALL queue the notification and deliver it when the Worker's session next becomes active.

---

### Requirement 7: Booking Management for Customers

**User Story:** As a Customer, I want to track the status of my bookings in real time, so that I always know what is happening with my job requests.

#### Acceptance Criteria

1. THE App SHALL display a bookings list screen for Customers showing all their bookings with current status, booking date, and Worker name and profile photo.
2. WHEN a Booking's status changes in the database and the Realtime_Service delivers the update within 3 seconds, THE App SHALL update the Customer's booking list screen without requiring a manual refresh.
3. IF the Realtime_Service does not deliver a booking status update within 3 seconds, THE App SHALL display a message stating "Booking status could not be refreshed. Please try again."
4. WHEN a Customer's `pending` Booking is explicitly accepted by a Worker, THE App SHALL display the Worker's phone number on the Booking detail screen.
5. WHEN a Customer wants to cancel a `pending` Booking, THE Booking_Service SHALL update the Booking status to `cancelled` and display a confirmation to the Customer.
6. IF a Customer attempts to cancel a Booking with status `in_progress` or `completed`, THEN THE Booking_Service SHALL reject the request and return an error indicating the booking cannot be cancelled in its current state.

---

### Requirement 8: Rating and Review System

**User Story:** As a Customer, I want to rate and review a worker after a job is completed, so that other customers can make informed hiring decisions.

#### Acceptance Criteria

1. WHEN a Booking reaches `completed` status, THE App SHALL display a rating prompt to the Customer on the Booking detail screen; the prompt SHALL remain visible until the Customer submits a rating or 30 days after the Booking's completion date, whichever comes first.
2. WHEN a Customer submits a rating with a numeric score between 1 and 5 (inclusive, integer) and an optional text review (maximum 300 characters), THE Rating_Service SHALL persist the rating and associate it with the Booking and the Worker.
3. IF a Customer attempts to submit a second rating for a Booking they have already rated, THEN THE Rating_Service SHALL reject the submission and return an error indicating a rating has already been submitted for this booking.
4. IF a Customer attempts to submit a rating for a Booking that is not in `completed` status, THEN THE Rating_Service SHALL reject the submission and return an error indicating ratings can only be submitted for completed bookings.
5. WHEN a new rating is submitted for a Worker, THE Worker_Service SHALL recalculate and update the Worker's average rating in the database.
6. THE Worker_Service SHALL calculate the average rating as the arithmetic mean of all submitted ratings for that Worker, rounded to two decimal places.
7. IF a Customer submits a rating with a score outside the range 1–5 or a review text exceeding 300 characters, THEN THE Rating_Service SHALL reject the submission and return an error indicating the invalid input.

---

### Requirement 9: Real-Time Updates

**User Story:** As a user, I want the app to reflect live changes without manual refreshes, so that I always see accurate and up-to-date information.

#### Acceptance Criteria

1. WHEN a Customer's search results screen becomes active, THE Realtime_Service SHALL establish a Supabase Realtime subscription for Worker availability changes.
2. WHEN a Worker's availability changes while a Customer is viewing search results, THE App SHALL update that Worker's availability indicator on the search results screen within 3 seconds.
3. WHEN a Customer's or Worker's bookings screen becomes active, THE Realtime_Service SHALL establish a Supabase Realtime subscription for Booking status changes.
4. WHEN a Booking's status changes while a Customer or Worker is viewing the bookings screen, THE App SHALL update the affected booking's status on the screen within 3 seconds.
5. WHEN the App moves to the background, THE Realtime_Service SHALL pause all active subscriptions.
6. WHEN the App returns to the foreground, THE Realtime_Service SHALL resume all paused subscriptions and trigger a data re-sync to fetch any changes that occurred while the App was in the background.
7. IF a Realtime_Service subscription drops or fails, THE App SHALL display an indicator that live updates are unavailable and attempt to re-establish the subscription automatically.

---

### Requirement 10: Notifications

**User Story:** As a user, I want to receive push notifications for important events, so that I don't miss bookings or status updates.

#### Acceptance Criteria

1. THE App SHALL request push notification permission from the user once per device installation, on the first launch after login.
2. WHEN a Worker receives a new `pending` Booking, THE App SHALL deliver a push notification to the Worker's device containing the Customer's name and the first 50 characters of the job description, truncated with an ellipsis if the description exceeds 50 characters.
3. WHEN a Customer's Booking status changes to `accepted`, `rejected`, `cancelled`, or `completed`, THE App SHALL deliver a push notification to the Customer's device stating the new status and the Worker's name.
4. WHERE a user has denied push notification permission, THE App SHALL continue to function and display an unread indicator on the bookings screen tab for new booking events.
5. IF a push notification fails to deliver to the device, THE App SHALL display the missed notification as an unread item on the bookings screen on the user's next app open.

---

### Requirement 11: App Navigation and Routing

**User Story:** As a user, I want clear and consistent navigation throughout the app, so that I can move between screens without confusion.

#### Acceptance Criteria

1. WHEN a Worker successfully logs in or restores a session, THE App SHALL navigate the Worker to the Worker home screen.
2. WHEN a Customer successfully logs in or restores a session, THE App SHALL navigate the Customer to the Customer home screen.
3. THE App SHALL implement a bottom navigation bar for Workers with tabs: Home, Bookings, and Profile.
4. THE App SHALL implement a bottom navigation bar for Customers with tabs: Search, Bookings, and Profile.
5. WHEN an unauthenticated user attempts to access any protected screen, THE App SHALL redirect the user to the login screen.
6. WHEN a user presses the Android back button on a root tab screen (Home, Search, or Profile), THE App SHALL exit the app rather than navigate to a previous screen.
7. WHEN a user presses the Android back button on a non-root screen, THE App SHALL navigate back to the previous screen in the navigation stack.
8. IF the App cannot determine the user's role after login or session restore, THEN THE Auth_Service SHALL log the user out and display an error indicating the account configuration is invalid.

---

### Requirement 12: Offline and Error Handling

**User Story:** As a user, I want the app to handle network errors gracefully, so that I understand what went wrong and can take corrective action.

#### Acceptance Criteria

1. WHEN a network request fails due to no internet connectivity, THE App SHALL display a message stating "No internet connection. Please check your network and try again."
2. WHEN a Supabase API call returns an unexpected error (HTTP 5xx), THE App SHALL display a message stating "Something went wrong. Please try again later."
3. IF an asynchronous operation takes longer than 300 milliseconds to complete, THEN THE App SHALL display a loading indicator for the duration of that operation.
4. IF an asynchronous operation completes in 300 milliseconds or less, THEN THE App SHALL NOT display a loading indicator.
5. WHEN an asynchronous operation completes (whether successfully or with an error), THE App SHALL dismiss the loading indicator (if shown) and display the result or error message.
6. IF a session token expires while the user is using the App, THEN THE Auth_Service SHALL attempt a silent token refresh within 10 seconds; IF the refresh fails within that window, THEN THE Auth_Service SHALL navigate the user to the login screen and display a message stating "Your session has expired. Please log in again."
