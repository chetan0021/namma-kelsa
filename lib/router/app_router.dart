/// GoRouter configuration for Namma-Kelsa.
///
/// Implements role-based redirect guards and a StatefulShellRoute so
/// that Worker and Customer each have their own bottom-navigation shells
/// with preserved tab state.
///
/// Route map:
///   /login
///   /register
///   /worker  (WorkerShell — StatefulShellRoute)
///     /worker/home
///     /worker/bookings
///     /worker/profile
///     /worker/profile/edit
///   /customer  (CustomerShell — StatefulShellRoute)
///     /customer/search
///     /customer/search/results
///     /customer/bookings
///     /customer/profile
///     /customer/worker/:workerId
///   /booking/:bookingId
///
/// Requirements: 11.1–11.8
library app_router;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/worker/screens/worker_home_screen.dart';
import '../features/worker/screens/worker_bookings_screen.dart';
import '../features/worker/screens/worker_profile_edit_screen.dart';
import '../features/customer/screens/customer_home_screen.dart';
import '../features/customer/screens/search_results_screen.dart';
import '../features/customer/screens/worker_detail_screen.dart';
import '../features/customer/screens/customer_bookings_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../features/booking/screens/booking_detail_screen.dart';
import '../models/enums.dart';
import '../providers/auth_provider.dart';
import 'worker_shell.dart';
import 'customer_shell.dart';

/// Provider that exposes the singleton [GoRouter].
final appRouterProvider = Provider<GoRouter>((ref) {
  // Listen to auth state changes to trigger router redirects.
  ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/login',
    debugLogDiagnostics: false,
    redirect: _globalRedirect(ref),
    routes: [
      // ── Public routes ────────────────────────────────────────────────────────
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ── Worker shell (tabbed navigation) ─────────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => WorkerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/worker/home',
              name: 'worker-home',
              builder: (context, state) => const WorkerHomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/worker/bookings',
              name: 'worker-bookings',
              builder: (context, state) => const WorkerBookingsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/worker/profile',
              name: 'worker-profile',
              builder: (context, state) => const ProfileScreen(),
              routes: [
                GoRoute(
                  path: 'edit',
                  name: 'worker-profile-edit',
                  builder: (context, state) => const WorkerProfileEditScreen(),
                ),
              ],
            ),
          ]),
        ],
      ),

      // ── Customer shell (tabbed navigation) ───────────────────────────────────
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => CustomerShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/search',
              name: 'customer-search',
              builder: (context, state) => const CustomerHomeScreen(),
              routes: [
                GoRoute(
                  path: 'results',
                  name: 'customer-search-results',
                  builder: (context, state) => const SearchResultsScreen(),
                ),
                GoRoute(
                  path: 'worker/:workerId',
                  name: 'worker-detail',
                  builder: (context, state) => WorkerDetailScreen(
                    workerId: state.pathParameters['workerId']!,
                  ),
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/bookings',
              name: 'customer-bookings',
              builder: (context, state) => const CustomerBookingsScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/customer/profile',
              name: 'customer-profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ]),
        ],
      ),

      // ── Shared booking detail ─────────────────────────────────────────────────
      GoRoute(
        path: '/booking/:bookingId',
        name: 'booking-detail',
        builder: (context, state) => BookingDetailScreen(
          bookingId: state.pathParameters['bookingId']!,
        ),
      ),
    ],
  );
});

/// Returns a GoRouter redirect callback that enforces authentication and
/// role-based routing guards.
GoRouterRedirect _globalRedirect(Ref ref) {
  return (BuildContext context, GoRouterState state) async {
    final user = Supabase.instance.client.auth.currentUser;
    final isLoggedIn = user != null;
    final isOnAuthRoute = state.matchedLocation == '/login' ||
        state.matchedLocation == '/register';

    // Unauthenticated users may only access /login and /register (Req 11.5).
    if (!isLoggedIn) {
      return isOnAuthRoute ? null : '/login';
    }

    // Logged-in users should not linger on auth routes — redirect to role home.
    if (isOnAuthRoute) {
      try {
        final role = await ref.read(currentUserRoleProvider.future);
        if (role == UserRole.worker) return '/worker/home';
        if (role == UserRole.customer) return '/customer/search';
        // Unknown role — log out and show error (Req 11.8).
        await ref.read(authServiceProvider).logout();
        return '/login';
      } catch (_) {
        return '/login';
      }
    }

    return null; // No redirect needed.
  };
}
