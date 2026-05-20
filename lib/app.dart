/// Root application widget for Namma-Kelsa.
///
/// Wires up [MaterialApp.router] with the GoRouter, app theme, and the
/// [_AppLifecycleObserver] that pauses / resumes Supabase Realtime
/// subscriptions as the app moves to the background and foreground.
///
/// Requirements: 1.8, 9.5, 9.6
library app;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import 'providers/realtime_provider.dart';
import 'providers/search_provider.dart';
import 'providers/booking_provider.dart';
import 'router/app_router.dart';

class NammaKelsaApp extends ConsumerStatefulWidget {
  const NammaKelsaApp({super.key});

  @override
  ConsumerState<NammaKelsaApp> createState() => _NammaKelsaAppState();
}

class _NammaKelsaAppState extends ConsumerState<NammaKelsaApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Pauses all Realtime subscriptions when the app goes to the background,
  /// and resumes + re-syncs them when it returns to the foreground (Req 9.5, 9.6).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final realtime = ref.read(realtimeServiceProvider);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      realtime.pauseAll();
    } else if (state == AppLifecycleState.resumed) {
      realtime.resumeAll();
      // Re-sync stale data that may have changed while backgrounded.
      ref.invalidate(searchResultsProvider);
      ref.invalidate(workerBookingsProvider);
      ref.invalidate(customerBookingsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Namma Kelsa',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      routerConfig: router,
    );
  }

  ThemeData _buildTheme() {
    const seedColor = Color(0xFF6750A4);
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: Brightness.light,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: GoogleFonts.interTextTheme(),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
      cardTheme: CardTheme(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
