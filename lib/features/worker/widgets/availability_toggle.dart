/// Availability toggle widget for Workers.
///
/// Displays the worker's current availability as a [Switch] with a text label.
/// Uses optimistic UI: the toggle flips immediately, then reverts with an error
/// snackbar if the server update fails (Req 3.1–3.3, 3.7).
library availability_toggle;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../providers/worker_provider.dart';

class AvailabilityToggle extends ConsumerWidget {
  const AvailabilityToggle({required this.workerId, super.key});

  final String workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final availAsync = ref.watch(availabilityNotifierProvider(workerId));

    return availAsync.when(
      loading: () => const SizedBox(
        height: 56,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => ListTile(
        leading: const Icon(Icons.error_outline, color: Colors.red),
        title: const Text('Could not load availability'),
        subtitle: Text(e.toString()),
      ),
      data: (isAvailable) => Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(
                isAvailable ? Icons.circle : Icons.circle_outlined,
                color: isAvailable ? Colors.green : Colors.grey,
                size: 16,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAvailable ? 'Available' : 'Unavailable',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isAvailable ? Colors.green : Colors.grey,
                          ),
                    ),
                    Text(
                      isAvailable
                          ? 'You are visible to customers'
                          : 'You are hidden from customers',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isAvailable,
                activeColor: Colors.green,
                onChanged: (_) async {
                  try {
                    await ref
                        .read(availabilityNotifierProvider(workerId).notifier)
                        .toggle();
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content:
                              Text(e.toString().replaceFirst('Exception: ', '')),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
