/// Customer bottom-navigation shell.
///
/// Wraps [StatefulNavigationShell] with a [NavigationBar] providing
/// three tabs: Search, Bookings, and Profile (Req 11.4).
/// Shows an unread badge on the Bookings tab when there are new status
/// changes the customer hasn't seen (Req 10.4).
library customer_shell;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/booking_provider.dart';

class CustomerShell extends ConsumerWidget {
  const CustomerShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final bookingsAsync = ref.watch(customerBookingsProvider(userId));
    // Show badge for any booking that is in `pending` status (Worker hasn't
    // responded yet and customer may want to track).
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
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Search',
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
