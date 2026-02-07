import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/search_remote_datasource.dart';
import '../../data/models/search_result_model.dart';
import '../../data/repositories/search_repository_impl.dart';

final searchRemoteDatasourceProvider = Provider<SearchRemoteDatasource>((ref) {
  return SearchRemoteDatasource(ref.watch(dioClientProvider));
});

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(searchRemoteDatasourceProvider));
});

final searchQueryProvider = StateProvider<String>((ref) => '');
final searchFilterProvider = StateProvider<String?>((ref) => null);

final searchResultsProvider =
    FutureProvider<List<SearchResultModel>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final filter = ref.watch(searchFilterProvider);
  if (query.isEmpty) return [];
  return ref
      .watch(searchRepositoryProvider)
      .search(query: query, type: filter);
});
