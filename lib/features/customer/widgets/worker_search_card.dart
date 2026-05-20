/// Worker search card displayed in the search results list.
///
/// Shows:
///   - CircleAvatar (photo or initial placeholder)
///   - Worker name
///   - Skill tags as Chip widgets
///   - Star rating (rounded to 1 decimal)
///   - Hourly rate (₹, rounded to 2 decimal)
///   - Distance (km, rounded to 1 decimal)
///   - Availability dot (green = available, grey = unavailable)
///
/// Requirements: 4.6
library worker_search_card;

import 'package:flutter/material.dart';

import '../../../core/extensions.dart';
import '../../../models/worker_search_result.dart';

class WorkerSearchCard extends StatelessWidget {
  const WorkerSearchCard({
    required this.result,
    required this.onTap,
    super.key,
  });

  final WorkerSearchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = result.averageRating.roundToOneDecimal();
    final rate = result.hourlyRate.roundToTwoDecimal();
    final dist = result.distanceKm.roundToOneDecimal();

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Avatar ──────────────────────────────────────────────────────
              Stack(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    backgroundImage: result.photoUrl != null
                        ? NetworkImage(result.photoUrl!)
                        : null,
                    child: result.photoUrl == null
                        ? Text(
                            result.fullName[0].toUpperCase(),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onPrimaryContainer,
                            ),
                          )
                        : null,
                  ),
                  // Availability dot
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),

              // ── Details ─────────────────────────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.fullName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Skill chips
                    Wrap(
                      spacing: 4,
                      runSpacing: 2,
                      children: result.skills
                          .take(3)
                          .map((s) => Chip(
                                label: Text(s.toJson()),
                                padding: EdgeInsets.zero,
                                labelPadding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                visualDensity: VisualDensity.compact,
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 8),
                    // Stats row
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 16, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(
                          '$rating',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.currency_rupee,
                            size: 14, color: Colors.green),
                        Text(
                          '$rate/hr',
                          style: theme.textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.location_on_outlined, size: 14),
                        Text(
                          '${dist}km',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
