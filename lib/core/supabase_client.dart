import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase project URL, injected at build time via --dart-define.
///
/// Usage:
///   flutter run --dart-define=SUPABASE_URL=https://your-project.supabase.co \
///               --dart-define=SUPABASE_ANON_KEY=your-anon-key
const String _supabaseUrl = String.fromEnvironment('SUPABASE_URL');

/// Supabase anonymous (public) API key, injected at build time via --dart-define.
const String _supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// The Supabase URL used to initialise the client.
///
/// Exposed so that [main.dart] can pass it to [Supabase.initialize] without
/// duplicating the `String.fromEnvironment` call.
String get supabaseUrl => _supabaseUrl;

/// The Supabase anonymous key used to initialise the client.
///
/// Exposed so that [main.dart] can pass it to [Supabase.initialize] without
/// duplicating the `String.fromEnvironment` call.
String get supabaseAnonKey => _supabaseAnonKey;

/// Convenience accessor for the initialised [SupabaseClient] singleton.
///
/// Requires [Supabase.initialize] to have been called in [main()] before use.
///
/// Example:
/// ```dart
/// final data = await supabaseClient.from('profiles').select().single();
/// ```
SupabaseClient get supabaseClient => Supabase.instance.client;
