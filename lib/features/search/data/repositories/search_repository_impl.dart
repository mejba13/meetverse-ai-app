import '../datasources/search_remote_datasource.dart';
import '../models/search_result_model.dart';

class SearchRepository {
  final SearchRemoteDatasource _remote;
  SearchRepository(this._remote);

  Future<List<SearchResultModel>> search({
    required String query,
    String? type,
  }) =>
      _remote.search(query: query, type: type);
}
