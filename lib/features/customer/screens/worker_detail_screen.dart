/// Worker detail screen — shown when a customer taps a search result.
///
/// Displays the full worker profile: hero photo, bio, skills, rate, rating,
/// completed bookings count, list of reviews, and the [BookingForm].
///
/// Requirements: 5.1, 5.2
library worker_detail_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/extensions.dart';
import '../../../providers/worker_provider.dart';
import '../../../providers/rating_provider.dart';
import '../widgets/booking_form.dart';

class WorkerDetailScreen extends ConsumerWidget {
  const WorkerDetailScreen({required this.workerId, super.key});

  final String workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(workerProfileProvider(workerId));
    final ratingsAsync = ref.watch(workerRatingsProvider(workerId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Worker Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
        data: (profile) {
          if (profile == null) {
            return const Center(child: Text('Worker not found.'));
          }
          final rating = profile.averageRating.roundToOneDecimal();

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Hero photo ───────────────────────────────────────────────
                Stack(
                  children: [
                    Container(
                      height: 220,
                      color: theme.colorScheme.primaryContainer,
                      child: profile.photoUrl != null
                          ? Image.network(
                              profile.photoUrl!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                            )
                          : Icon(
                              Icons.person,
                              size: 100,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                    ),
                    // Availability badge
                    Positioned(
                      bottom: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: profile.isAvailable
                              ? Colors.green
                              : Colors.grey,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          profile.isAvailable ? '● Available' : '○ Unavailable',
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
                  ],
                ),

                // ── Info section ─────────────────────────────────────────────
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.fullName,
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile.city,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.outline,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Stats row
                      Row(
                        children: [
                          _statChip(Icons.star_rounded, '$rating',
                              Colors.amber, context),
                          const SizedBox(width: 8),
                          _statChip(
                            Icons.currency_rupee,
                            '${profile.hourlyRate.roundToTwoDecimal()}/hr',
                            Colors.green,
                            context,
                          ),
                          const SizedBox(width: 8),
                          _statChip(
                            Icons.check_circle_outline,
                            '${profile.completedBookingsCount} jobs',
                            theme.colorScheme.primary,
                            context,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Skills
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: profile.skills
                            .map((s) => Chip(label: Text(s.toJson())))
                            .toList(),
                      ),

                      // Bio
                      if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('About',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 8),
                        Text(profile.bio!),
                      ],

                      const Divider(height: 40),

                      // Booking form
                      BookingForm(workerId: workerId),

                      const Divider(height: 40),

                      // Reviews
                      Text('Reviews',
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      ratingsAsync.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (e, _) => Text('Could not load reviews: $e'),
                        data: (ratings) {
                          if (ratings.isEmpty) {
                            return const Text('No reviews yet.',
                                style: TextStyle(color: Colors.grey));
                          }
                          return Column(
                            children: ratings.map((r) {
                              return Card(
                                margin:
                                    const EdgeInsets.only(bottom: 8),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: List.generate(
                                          5,
                                          (i) => Icon(
                                            i < r.score
                                                ? Icons.star_rounded
                                                : Icons.star_outline_rounded,
                                            size: 16,
                                            color: Colors.amber,
                                          ),
                                        ),
                                      ),
                                      if (r.reviewText != null &&
                                          r.reviewText!.isNotEmpty) ...[
                                        const SizedBox(height: 6),
                                        Text(r.reviewText!),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _statChip(
      IconData icon, String label, Color color, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }
}
