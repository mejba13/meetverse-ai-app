import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/action_items_remote_datasource.dart';
import '../../data/models/action_item_model.dart';
import '../../data/repositories/action_items_repository_impl.dart';

final actionItemsRemoteDatasourceProvider = Provider<ActionItemsRemoteDatasource>((ref) {
  return ActionItemsRemoteDatasource(ref.watch(dioClientProvider));
});

final actionItemsRepositoryProvider = Provider<ActionItemsRepository>((ref) {
  return ActionItemsRepository(ref.watch(actionItemsRemoteDatasourceProvider));
});

final actionItemsFilterProvider = StateProvider<String?>((ref) => null);

final actionItemsProvider = FutureProvider<List<ActionItemModel>>((ref) {
  final filter = ref.watch(actionItemsFilterProvider);
  return ref.watch(actionItemsRepositoryProvider).getAll(status: filter);
});
