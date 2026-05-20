/// Customer home / search screen.
///
/// Displays a skill filter chip row and a "Search Nearby" button.
/// On tap: obtains GPS coordinates (10-second timeout), updates
/// [SearchParamsNotifier], and navigates to search results.
///
/// Requirements: 4.1, 4.4, 4.5
library customer_home_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/exceptions.dart';
import '../../../models/enums.dart';
import '../../../providers/search_provider.dart';
import '../../../providers/notification_provider.dart';
import '../../../services/location_service.dart';
import '../widgets/skill_filter_chip.dart';

class CustomerHomeScreen extends ConsumerStatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  ConsumerState<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends ConsumerState<CustomerHomeScreen> {
  SkillCategory? _selectedSkill;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  Future<void> _initNotifications() async {
    try {
      final notifService = ref.read(notificationServiceProvider);
      await notifService.requestPermission();
      final token = await notifService.getFcmToken();
      final userId = Supabase.instance.client.auth.currentUser?.id;
      if (token != null && userId != null) {
        await notifService.saveFcmToken(userId, token);
      }
    } catch (_) {
      // Ignore notification setup errors
    }
  }

  Future<void> _search() async {
    if (_selectedSkill == null) {
      setState(() => _error = 'Please select a skill first.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pos = await LocationService().getCurrentLocation();
      ref.read(searchParamsNotifierProvider.notifier).update(
            SearchParams(
              skill: _selectedSkill!,
              latitude: pos.latitude,
              longitude: pos.longitude,
            ),
          );
      if (mounted) context.push('/customer/search/results');
    } on LocationTimeoutException {
      setState(() =>
          _error = 'Location could not be determined. Please enable GPS.');
    } catch (e) {
      setState(
          () => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Find a Worker')),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Hero header ─────────────────────────────────────────────────
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.tertiary,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Find skilled workers\nnear you',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Select a skill and tap Search to find available workers within 50 km.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // ── Skill selector ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text('Select a skill',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ),
            SkillFilterChip(
              selected: _selectedSkill,
              onSelected: (skill) => setState(() => _selectedSkill = skill),
            ),

            // ── Error message ────────────────────────────────────────────────
            if (_error != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _error!,
                      style: TextStyle(
                          color: theme.colorScheme.onErrorContainer),
                    ),
                  ),
                ),
              ),

            const Spacer(),

            // ── Search button ────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton.icon(
                onPressed: _loading ? null : _search,
                icon: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.my_location),
                label:
                    Text(_loading ? 'Getting location…' : 'Search Nearby'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
