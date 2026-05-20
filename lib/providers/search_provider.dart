/// Search providers for Namma-Kelsa.
///
/// Requirements: 4.1–4.10
library search_provider;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/enums.dart';
import '../models/worker_search_result.dart';
import '../services/search_service.dart';

/// Singleton [SearchService] provider.
final searchServiceProvider = Provider<SearchService>((ref) => SearchService());

/// Holds the current search parameters. `null` means no search yet.
class SearchParams {
  final SkillCategory skill;
  final double latitude;
  final double longitude;

  const SearchParams({
    required this.skill,
    required this.latitude,
    required this.longitude,
  });
}

class SearchParamsNotifier extends StateNotifier<SearchParams?> {
  SearchParamsNotifier() : super(null);

  void update(SearchParams params) => state = params;
  void clear() => state = null;
}

final searchParamsNotifierProvider =
    StateNotifierProvider<SearchParamsNotifier, SearchParams?>((ref) {
  return SearchParamsNotifier();
});

/// Executes the search whenever params change.
final searchResultsProvider =
    FutureProvider<List<WorkerSearchResult>>((ref) async {
  final params = ref.watch(searchParamsNotifierProvider);
  if (params == null) return [];

  return ref.read(searchServiceProvider).searchWorkers(
        skill: params.skill,
        latitude: params.latitude,
        longitude: params.longitude,
      );
});
