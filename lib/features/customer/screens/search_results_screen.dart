/// Search results screen.
///
/// Displays the list of available workers matching the customer's selected
/// skill and GPS location, ordered by ascending distance. Supports realtime
/// availability updates and shows an error+retry if the search times out.
///
/// Requirements: 4.1–4.10, 9.1, 9.2, 9.7
library search_results_screen;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/realtime_status_banner.dart';
import '../../../providers/search_provider.dart';
import '../../../providers/realtime_provider.dart';
import '../widgets/worker_search_card.dart';

class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(searchResultsProvider);

    // Subscribe to availability changes for the returned workers (Req 9.1, 9.2).
    resultsAsync.whenData((results) {
      if (results.isNotEmpty) {
        ref.watch(
          workerAvailabilityStreamProvider(
            results.map((r) => r.workerId).toList(),
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Workers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Retry',
            onPressed: () => ref.invalidate(searchResultsProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          const RealtimeStatusBanner(),
          Expanded(
            child: resultsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.wifi_off_outlined,
                          size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        e.toString().replaceFirst('Exception: ', ''),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                        onPressed: () =>
                            ref.invalidate(searchResultsProvider),
                      ),
                    ],
                  ),
                ),
              ),
              data: (results) {
                if (results.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.search_off,
                              size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No available workers found\nfor the selected skill in your area.',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(searchResultsProvider),
                  child: ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final result = results[index];
                      return WorkerSearchCard(
                        result: result,
                        onTap: () => context.push(
                          '/customer/search/worker/${result.workerId}',
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
