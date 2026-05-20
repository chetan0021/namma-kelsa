/// Worker providers for Namma-Kelsa.
///
/// Requirements: 2.1–2.11, 3.1–3.3, 3.7
library worker_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/worker_profile.dart';
import '../services/worker_service.dart';
import '../services/storage_service.dart';

/// Singleton [WorkerService] provider.
final workerServiceProvider = Provider<WorkerService>((ref) {
  return WorkerService(storageService: StorageService());
});

/// Fetches and caches a worker's profile by ID.
final workerProfileProvider =
    FutureProvider.family<WorkerProfile?, String>((ref, workerId) async {
  return ref.read(workerServiceProvider).getProfile(workerId);
});

/// Notifier that manages availability toggle with optimistic UI + rollback.
///
/// Requirements: 3.1–3.3
class AvailabilityNotifier extends StateNotifier<AsyncValue<bool>> {
  final String workerId;
  final WorkerService _service;

  AvailabilityNotifier(this.workerId, this._service)
      : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final profile = await _service.getProfile(workerId);
      state = AsyncValue.data(profile?.isAvailable ?? false);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Toggles availability with optimistic update and rollback on error.
  Future<void> toggle() async {
    final previous = state.valueOrNull ?? false;
    final next = !previous;

    // Optimistic update
    state = AsyncValue.data(next);

    try {
      await _service.toggleAvailability(workerId, next);
    } catch (e, st) {
      // Rollback on failure (Req 3.3)
      state = AsyncValue.data(previous);
      rethrow;
    }
  }
}

/// Provider family for [AvailabilityNotifier].
final availabilityNotifierProvider = StateNotifierProvider.family<
    AvailabilityNotifier, AsyncValue<bool>, String>((ref, workerId) {
  return AvailabilityNotifier(workerId, ref.read(workerServiceProvider));
});
