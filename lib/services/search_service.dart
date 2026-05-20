/// Worker search service for Namma-Kelsa.
///
/// Calls the PostGIS RPC `search_workers_nearby` to find available workers
/// by skill and GPS proximity.
///
/// Requirements: 4.1–4.3, 4.7, 4.9
library search_service;

import 'package:supabase_flutter/supabase_flutter.dart' as supa;

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../models/enums.dart';
import '../models/worker_search_result.dart';

class SearchService {
  supa.SupabaseClient get _client => supa.Supabase.instance.client;

  /// Searches for available workers near [latitude]/[longitude] with [skill].
  ///
  /// Returns up to [limit] results ordered by ascending distance.
  /// Radius defaults to [kMaxSearchRadiusKm] (50 km).
  ///
  /// Throws [NetworkException] or [ServerException] on failure.
  Future<List<WorkerSearchResult>> searchWorkers({
    required SkillCategory skill,
    required double latitude,
    required double longitude,
    double radiusKm = kMaxSearchRadiusKm,
    int limit = kMaxSearchResults,
  }) async {
    try {
      final response = await _client.rpc(
        'search_workers_nearby',
        params: {
          'p_lat': latitude,
          'p_lng': longitude,
          'p_skill': skill.toJson(),
          'p_radius_m': radiusKm * 1000,
          'p_limit': limit,
        },
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw const NetworkException(),
      );

      final rows = response as List<dynamic>;
      return rows
          .map((row) =>
              WorkerSearchResult.fromJson(row as Map<String, dynamic>))
          .toList();
    } on NetworkException {
      rethrow;
    } on supa.PostgrestException catch (e) {
      final msg = e.message.toLowerCase();
      if (msg.contains('network') || msg.contains('connection')) {
        throw const NetworkException();
      }
      throw const ServerException();
    } catch (e) {
      final msg = e.toString().toLowerCase();
      if (msg.contains('socketexception') ||
          msg.contains('network') ||
          msg.contains('failed host lookup') ||
          msg.contains('timeoutexception')) {
        throw const NetworkException();
      }
      throw const ServerException();
    }
  }
}
