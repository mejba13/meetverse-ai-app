import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/org_remote_datasource.dart';
import '../../data/models/organization_model.dart';
import '../../data/repositories/org_repository_impl.dart';

final orgRemoteDatasourceProvider = Provider<OrgRemoteDatasource>((ref) {
  return OrgRemoteDatasource(ref.watch(dioClientProvider));
});

final orgRepositoryProvider = Provider<OrgRepository>((ref) {
  return OrgRepository(ref.watch(orgRemoteDatasourceProvider));
});

final organizationProvider = FutureProvider.family<OrganizationModel, String>((ref, orgId) {
  return ref.watch(orgRepositoryProvider).getOrganization(orgId);
});

final orgMembersProvider = FutureProvider.family<List<OrgMember>, String>((ref, orgId) {
  return ref.watch(orgRepositoryProvider).getMembers(orgId);
});
