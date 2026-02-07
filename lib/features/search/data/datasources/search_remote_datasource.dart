import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/search_result_model.dart';

class SearchRemoteDatasource {
  final DioClient _client;
  SearchRemoteDatasource(this._client);

  Future<List<SearchResultModel>> search({
    required String query,
    String? type,
  }) async {
    return _client.get(
      ApiEndpoints.search,
      queryParameters: {
        'q': query,
        'type': ?type,
      },
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => SearchResultModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }
}
