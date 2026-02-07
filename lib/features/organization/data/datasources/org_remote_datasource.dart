import '../../../../core/network/dio_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/organization_model.dart';

class OrgRemoteDatasource {
  final DioClient _client;
  OrgRemoteDatasource(this._client);

  Future<OrganizationModel> getOrganization(String id) async {
    return _client.get(
      ApiEndpoints.organization(id),
      parser: (data) {
        final d = data is Map<String, dynamic> && data['data'] is Map
            ? Map<String, dynamic>.from(data['data'] as Map)
            : data is Map<String, dynamic> ? data : <String, dynamic>{};
        return OrganizationModel.fromJson(d);
      },
    );
  }

  Future<List<OrgMember>> getMembers(String orgId) async {
    return _client.get(
      ApiEndpoints.orgMembers(orgId),
      parser: (data) {
        final list = data is Map<String, dynamic> ? (data['data'] as List?) ?? [] : [];
        return list.map((e) => OrgMember.fromJson(e as Map<String, dynamic>)).toList();
      },
    );
  }
}
