/// Authentication service for Namma-Kelsa.
///
/// Wraps Supabase Auth to provide registration, login, logout, session
/// management, and auth-state streaming.  All Supabase-level errors are
/// translated into app-level [AppException] subclasses so callers never
/// need to import `supabase_flutter` directly.
///
/// Requirements: 1.1–1.10
library auth_service;

import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../core/validators.dart';
import '../models/enums.dart';

/// Result returned by [AuthService.register] and [AuthService.login].
///
/// Carries the authenticated [supa.User] so callers can read the user id
/// without an extra round-trip.
class AuthResult {
  /// The Supabase [supa.User] created or authenticated by the operation.
  final supa.User user;

  const AuthResult({required this.user});
}

/// Service responsible for all authentication operations.
///
/// Obtain an instance via the Riverpod provider defined in
/// `lib/providers/auth_provider.dart`.
class AuthService {
  AuthService();

  // ── Private helpers ────────────────────────────────────────────────────────

  supa.SupabaseClient get _client => supa.Supabase.instance.client;

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Registers a new user account.
  ///
  /// Steps:
  /// 1. Validates all fields using [validators.dart] functions.
  /// 2. Calls `Supabase.auth.signUp`.
  /// 3. Inserts a row into the `profiles` table.
  ///
  /// Throws:
  /// - [ValidationException] when any field fails validation (Req 1.2, 1.4,
  ///   1.9, 1.10).
  /// - [AuthException] with `"Email already in use."` when Supabase reports a
  ///   duplicate email (Req 1.3).
  /// - [NetworkException] on connectivity failure (Req 12.1).
  /// - [ServerException] on HTTP 5xx (Req 12.2).
  Future<AuthResult> register({
    required String email,
    required String password,
    required String fullName,
    required String phone,
    required UserRole role,
  }) async {
    // ── 1. Validate all fields ──────────────────────────────────────────────
    final emailError = validateEmail(email);
    if (emailError != null) throw ValidationException(emailError);

    final passwordError = validatePassword(password);
    if (passwordError != null) throw ValidationException(passwordError);

    final nameError = validateFullName(fullName);
    if (nameError != null) throw ValidationException(nameError);

    final phoneError = validatePhone(phone);
    if (phoneError != null) throw ValidationException(phoneError);

    // ── 2. Create Supabase Auth account ────────────────────────────────────
    supa.User user;
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password,
      );

      if (response.user == null) {
        // Supabase returns a null user when email confirmation is required and
        // the user already exists (duplicate).  Treat as duplicate.
        throw const AuthException('Email already in use.');
      }

      user = response.user!;
    } on supa.AuthException catch (e) {
      _rethrowAuthException(e);
      // _rethrowAuthException always throws; this line is unreachable but
      // required to satisfy the Dart flow-analysis.
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }

    // ── 3. Insert profile row ──────────────────────────────────────────────
    try {
      await _client.from(kProfilesTable).insert({
        'id': user.id,
        'full_name': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'role': role.toJson(),
      });
    } on supa.AuthException catch (e) {
      _rethrowAuthException(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }

    return AuthResult(user: user);
  }

  /// Authenticates an existing user with email and password.
  ///
  /// Throws:
  /// - [AuthException] with `"Invalid email or password."` on any auth
  ///   failure (Req 1.6).
  /// - [NetworkException] on connectivity failure (Req 12.1).
  /// - [ServerException] on HTTP 5xx (Req 12.2).
  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );

      if (response.user == null) {
        throw const AuthException('Invalid email or password.');
      }

      return AuthResult(user: response.user!);
    } on supa.AuthException {
      // Any Supabase auth error during login maps to the same user-facing
      // message (Req 1.6).
      throw const AuthException('Invalid email or password.');
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Signs the current user out and invalidates the local session (Req 1.7).
  ///
  /// Throws [NetworkException] or [ServerException] on infrastructure errors.
  Future<void> logout() async {
    try {
      await _client.auth.signOut();
    } on supa.AuthException catch (e) {
      _rethrowAuthException(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Returns the current local [supa.Session] without a network call (Req 1.8).
  ///
  /// Returns `null` when no session is stored on the device.
  Future<supa.Session?> restoreSession() async {
    return _client.auth.currentSession;
  }

  /// Attempts a silent token refresh (Req 12.6).
  ///
  /// Throws [SessionExpiredException] when the refresh fails.
  Future<void> refreshSession() async {
    try {
      await _client.auth.refreshSession();
    } on supa.AuthException {
      throw const SessionExpiredException();
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Stream of [supa.AuthState] events emitted by Supabase Auth.
  ///
  /// Consumers can watch this stream to react to sign-in, sign-out, and
  /// token-refresh events.
  Stream<supa.AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  /// The currently authenticated [supa.User], or `null` if not signed in.
  supa.User? get currentUser => _client.auth.currentUser;

  /// The UUID of the currently authenticated user, or `null` if not signed in.
  String? get currentUserId => currentUser?.id;

  // ── Private error-translation helpers ─────────────────────────────────────

  /// Translates a [supa.AuthException] into an app-level [AppException].
  ///
  /// Never returns normally — always throws.
  Never _rethrowAuthException(supa.AuthException e) {
    final msg = e.message.toLowerCase();

    if (msg.contains('already registered') ||
        msg.contains('user already registered') ||
        msg.contains('email already') ||
        msg.contains('already in use')) {
      throw const AuthException('Email already in use.');
    }

    if (msg.contains('password') && msg.contains('characters')) {
      throw const AuthException('Password must be at least 8 characters.');
    }

    if (msg.contains('invalid login') ||
        msg.contains('invalid credentials') ||
        msg.contains('invalid email or password')) {
      throw const AuthException('Invalid email or password.');
    }

    if (msg.contains('session') && msg.contains('expired')) {
      throw const SessionExpiredException();
    }

    // Generic auth error — surface the original message wrapped in AuthException.
    throw AuthException(e.message);
  }

  /// Translates connectivity and server errors into [NetworkException] or
  /// [ServerException].
  ///
  /// If the error is neither, it is re-thrown as-is.
  void _rethrowNetworkOrServer(Object e) {
    final msg = e.toString().toLowerCase();

    if (msg.contains('socketexception') ||
        msg.contains('network is unreachable') ||
        msg.contains('failed host lookup') ||
        msg.contains('connection refused') ||
        msg.contains('no internet') ||
        msg.contains('network error')) {
      throw const NetworkException();
    }

    if (msg.contains('500') ||
        msg.contains('502') ||
        msg.contains('503') ||
        msg.contains('504') ||
        msg.contains('internal server error') ||
        msg.contains('bad gateway') ||
        msg.contains('service unavailable')) {
      throw const ServerException();
    }

    // Not a known network/server error — let the caller re-throw.
  }
}
