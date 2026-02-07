import '../datasources/org_remote_datasource.dart';
import '../models/organization_model.dart';

class OrgRepository {
  final OrgRemoteDatasource _remote;
  OrgRepository(this._remote);

  Future<OrganizationModel> getOrganization(String id) => _remote.getOrganization(id);
  Future<List<OrgMember>> getMembers(String orgId) => _remote.getMembers(orgId);
}
