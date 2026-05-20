/// Worker bottom-navigation shell.
///
/// Wraps [StatefulNavigationShell] with a [BottomNavigationBar] providing
/// three tabs: Home, Bookings, and Profile (Req 11.3).
/// Shows an unread badge on the Bookings tab when there are pending bookings
/// (Req 10.4).
library worker_shell;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/booking_provider.dart';

class WorkerShell extends ConsumerWidget {
  const WorkerShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final bookingsAsync = ref.watch(workerBookingsProvider(userId));
    final pendingCount = bookingsAsync.valueOrNull
            ?.where((b) => b.status.name == 'pending')
            .length ??
        0;

    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.calendar_today_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingCount > 0,
              label: Text('$pendingCount'),
              child: const Icon(Icons.calendar_today),
            ),
            label: 'Bookings',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
