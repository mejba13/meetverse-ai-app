import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/action_item_model.dart';

class ActionItemsRemoteDatasource {
  final DioClient _client;
  ActionItemsRemoteDatasource(this._client);

  Future<List<ActionItemModel>> getAll({String? status}) async {
    return _client.get(
      ApiEndpoints.actionItems,
      queryParameters: status != null ? {'status': status} : null,
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => ActionItemModel.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }

  Future<ActionItemModel> create(Map<String, dynamic> data) async {
    return _client.post(
      ApiEndpoints.actionItems,
      data: data,
      parser: (d) {
        final parsed = d is Map<String, dynamic> && d['data'] is Map
            ? Map<String, dynamic>.from(d['data'] as Map)
            : d is Map<String, dynamic> ? d : <String, dynamic>{};
        return ActionItemModel.fromJson(parsed);
      },
    );
  }

  Future<ActionItemModel> update(String id, Map<String, dynamic> data) async {
    return _client.patch(
      ApiEndpoints.actionItem(id),
      data: data,
      parser: (d) {
        final parsed = d is Map<String, dynamic> && d['data'] is Map
            ? Map<String, dynamic>.from(d['data'] as Map)
            : d is Map<String, dynamic> ? d : <String, dynamic>{};
        return ActionItemModel.fromJson(parsed);
      },
    );
  }

  Future<void> complete(String id) async {
    await _client.post(ApiEndpoints.completeActionItem(id), parser: (_) {});
  }

  Future<void> delete(String id) async {
    await _client.delete(ApiEndpoints.actionItem(id), parser: (_) {});
  }
}
