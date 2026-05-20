/// Profile screen — shared between Worker and Customer.
///
/// Shows user's avatar, full name, email, phone.
/// Workers get an "Edit Profile" button navigating to the edit screen.
/// Everyone gets a "Logout" button.
///
/// Requirements: 1.7, 11.3, 11.4
library profile_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/enums.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/worker_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = Supabase.instance.client.auth.currentUser;
    final roleAsync = ref.watch(currentUserRoleProvider);
    final userId = user?.id ?? '';
    final profileAsync = ref.watch(workerProfileProvider(userId));

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () => _logout(context, ref),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ── Avatar ──────────────────────────────────────────────────────
              Center(
                child: roleAsync.when(
                  loading: () => const CircleAvatar(
                    radius: 48,
                    child: CircularProgressIndicator(),
                  ),
                  error: (_, __) => CircleAvatar(
                    radius: 48,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(Icons.person,
                        size: 48,
                        color: theme.colorScheme.onPrimaryContainer),
                  ),
                  data: (role) {
                    final photoUrl = role == UserRole.worker
                        ? profileAsync.valueOrNull?.photoUrl
                        : null;
                    return CircleAvatar(
                      radius: 48,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      backgroundImage: photoUrl != null
                          ? NetworkImage(photoUrl)
                          : null,
                      child: photoUrl == null
                          ? Text(
                              (user?.email ?? '?')[0].toUpperCase(),
                              style: TextStyle(
                                fontSize: 36,
                                fontWeight: FontWeight.bold,
                                color:
                                    theme.colorScheme.onPrimaryContainer,
                              ),
                            )
                          : null,
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // ── User info cards ──────────────────────────────────────────────
              _infoTile(
                context,
                icon: Icons.person_outline,
                label: 'Name',
                value: roleAsync.when(
                  loading: () => '…',
                  error: (_, __) => user?.email ?? '—',
                  data: (role) => role == UserRole.worker
                      ? (profileAsync.valueOrNull?.fullName ?? user?.email ?? '—')
                      : (user?.email ?? '—'),
                ),
              ),
              const SizedBox(height: 12),
              _infoTile(
                context,
                icon: Icons.email_outlined,
                label: 'Email',
                value: user?.email ?? '—',
              ),
              const SizedBox(height: 12),
              roleAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (role) {
                  final phone = role == UserRole.worker
                      ? (profileAsync.valueOrNull?.phone ?? '—')
                      : '—';
                  return _infoTile(
                    context,
                    icon: Icons.phone_outlined,
                    label: 'Phone',
                    value: phone,
                  );
                },
              ),
              const SizedBox(height: 12),
              _infoTile(
                context,
                icon: Icons.badge_outlined,
                label: 'Role',
                value: roleAsync.when(
                  loading: () => '…',
                  error: (_, __) => '—',
                  data: (role) =>
                      role == UserRole.worker ? 'Worker' : 'Customer',
                ),
              ),

              const SizedBox(height: 32),

              // ── Edit Profile (Workers only) ──────────────────────────────────
              roleAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (role) => role == UserRole.worker
                    ? ElevatedButton.icon(
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit Profile'),
                        onPressed: () =>
                            context.push('/worker/profile/edit'),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),

              // ── Logout ───────────────────────────────────────────────────────
              OutlinedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Logout',
                    style: TextStyle(color: Colors.red)),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.red),
                ),
                onPressed: () => _logout(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(authServiceProvider).logout();
      if (context.mounted) context.go('/login');
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Logout failed: $e')),
        );
      }
    }
  }

  Widget _infoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.outline)),
              const SizedBox(height: 2),
              Text(value,
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
