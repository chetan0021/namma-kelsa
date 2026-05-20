/// Worker profile service for Namma-Kelsa.
///
/// Handles creating/updating worker profiles, toggling availability,
/// and fetching worker data from Supabase.
///
/// Requirements: 2.1–2.11, 3.1–3.3
library worker_service;

import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../core/validators.dart';
import '../models/enums.dart';
import '../models/worker_profile.dart';
import '../models/worker_profile_input.dart';
import 'storage_service.dart';

class WorkerService {
  final StorageService _storageService;

  WorkerService({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  supa.SupabaseClient get _client => supa.Supabase.instance.client;

  /// Creates or updates a worker profile (upsert on `id`).
  ///
  /// Validates all fields, optionally uploads a photo, then upserts into
  /// `worker_profiles`. Returns the persisted [WorkerProfile].
  ///
  /// Throws [ValidationException] for invalid inputs (Req 2.3, 2.4, 2.10).
  Future<WorkerProfile> createOrUpdateProfile(WorkerProfileInput input) async {
    // Validate fields
    final nameError = validateFullName(input.fullName);
    if (nameError != null) throw ValidationException(nameError);

    final phoneError = validatePhone(input.phone);
    if (phoneError != null) throw ValidationException(phoneError);

    if (input.skills.isEmpty) {
      throw const ValidationException('Please select at least one skill.');
    }

    final rateError = validateHourlyRate(input.hourlyRate);
    if (rateError != null) throw ValidationException(rateError);

    if (input.bio != null) {
      final bioError = validateBio(input.bio);
      if (bioError != null) throw ValidationException(bioError);
    }

    final userId = _client.auth.currentUser?.id;
    if (userId == null) throw const AuthException('Not authenticated.');

    // Upload photo if provided
    String? photoUrl;
    if (input.photoFile != null) {
      photoUrl = await _storageService.uploadProfilePhoto(
        userId: userId,
        imageFile: input.photoFile!,
      );
    }

    // Build upsert payload
    final payload = <String, dynamic>{
      'id': userId,
      'full_name': input.fullName.trim(),
      'phone': input.phone.trim(),
      'bio': input.bio,
      'skills': input.skills.map((s) => s.toJson()).toList(),
      'hourly_rate': input.hourlyRate,
      'city': input.city.trim(),
      'updated_at': DateTime.now().toIso8601String(),
    };

    if (photoUrl != null) payload['photo_url'] = photoUrl;

    // Include location if provided
    if (input.latitude != null && input.longitude != null) {
      // PostGIS GEOGRAPHY point as WKT
      payload['location'] =
          'POINT(${input.longitude} ${input.latitude})';
    }

    try {
      final response = await _client
          .from(kWorkerProfilesTable)
          .upsert(payload, onConflict: 'id')
          .select()
          .single();

      return WorkerProfile.fromJson(response);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Fetches a worker profile by [workerId]. Returns `null` if not found.
  Future<WorkerProfile?> getProfile(String workerId) async {
    try {
      final response = await _client
          .from(kWorkerProfilesTable)
          .select()
          .eq('id', workerId)
          .maybeSingle();

      if (response == null) return null;
      return WorkerProfile.fromJson(response);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Toggles the worker's availability flag (Req 3.1, 3.2).
  ///
  /// Throws [ServerException] on DB failure so the UI can revert the toggle.
  Future<void> toggleAvailability(String workerId, bool isAvailable) async {
    try {
      await _client
          .from(kWorkerProfilesTable)
          .update({
            'is_available': isAvailable,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', workerId);
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  /// Fetches multiple worker profiles by a list of IDs.
  Future<List<WorkerProfile>> getWorkersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    try {
      final response = await _client
          .from(kWorkerProfilesTable)
          .select()
          .inFilter('id', ids);

      return (response as List)
          .map((row) => WorkerProfile.fromJson(row as Map<String, dynamic>))
          .toList();
    } on supa.PostgrestException catch (e) {
      _rethrowPostgrest(e);
      rethrow;
    } catch (e) {
      _rethrowNetworkOrServer(e);
      rethrow;
    }
  }

  // ── Error helpers ──────────────────────────────────────────────────────────

  Never _rethrowPostgrest(supa.PostgrestException e) {
    final msg = e.message.toLowerCase();
    if (msg.contains('network') || msg.contains('connection')) {
      throw const NetworkException();
    }
    throw ServerException();
  }

  void _rethrowNetworkOrServer(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('socketexception') ||
        msg.contains('network') ||
        msg.contains('failed host lookup') ||
        msg.contains('connection refused')) {
      throw const NetworkException();
    }
    throw const ServerException();
  }
}
