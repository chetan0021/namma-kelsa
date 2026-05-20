/// Auth providers for Namma-Kelsa.
///
/// Requirements: 1.5, 1.7, 1.8, 11.1, 11.2, 11.5, 11.8
library auth_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../models/enums.dart';
import '../services/auth_service.dart';

/// Singleton [AuthService] provider.
final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Stream of Supabase [AuthState] events.
final authStateProvider = StreamProvider<supa.AuthState>((ref) {
  return supa.Supabase.instance.client.auth.onAuthStateChange;
});

/// Resolves the current user's role from the `profiles` table.
/// Returns `null` when no user is signed in.
final currentUserRoleProvider = FutureProvider<UserRole?>((ref) async {
  final user = supa.Supabase.instance.client.auth.currentUser;
  if (user == null) return null;

  final data = await supa.Supabase.instance.client
      .from('profiles')
      .select('role')
      .eq('id', user.id)
      .single();

  return userRoleFromJson(data['role'] as String);
});
