import '../datasources/action_items_remote_datasource.dart';
import '../models/action_item_model.dart';

class ActionItemsRepository {
  final ActionItemsRemoteDatasource _remote;
  ActionItemsRepository(this._remote);

  Future<List<ActionItemModel>> getAll({String? status}) => _remote.getAll(status: status);
  Future<ActionItemModel> create(Map<String, dynamic> data) => _remote.create(data);
  Future<ActionItemModel> update(String id, Map<String, dynamic> data) => _remote.update(id, data);
  Future<void> complete(String id) => _remote.complete(id);
  Future<void> delete(String id) => _remote.delete(id);
}
