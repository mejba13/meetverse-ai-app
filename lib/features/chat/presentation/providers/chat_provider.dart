import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/chat_remote_datasource.dart';
import '../../data/models/chat_message_model.dart';
import '../../data/repositories/chat_repository_impl.dart';

final chatRemoteDatasourceProvider = Provider<ChatRemoteDatasource>((ref) {
  return ChatRemoteDatasource(ref.watch(dioClientProvider));
});

final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  return ChatRepository(ref.watch(chatRemoteDatasourceProvider));
});

final chatMessagesProvider = StateNotifierProvider.family<ChatNotifier, AsyncValue<List<ChatMessageModel>>, String>((ref, meetingId) {
  return ChatNotifier(ref.watch(chatRepositoryProvider), meetingId);
});

class ChatNotifier extends StateNotifier<AsyncValue<List<ChatMessageModel>>> {
  final ChatRepository _repo;
  final String _meetingId;
  Timer? _pollTimer;

  ChatNotifier(this._repo, this._meetingId) : super(const AsyncLoading()) {
    _load();
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) => _load());
  }

  Future<void> _load() async {
    try {
      final messages = await _repo.getMessages(_meetingId);
      if (mounted) state = AsyncData(messages);
    } catch (e, s) {
      if (state is AsyncLoading) state = AsyncError(e, s);
    }
  }

  Future<void> sendMessage(String content) async {
    try {
      final msg = await _repo.sendMessage(_meetingId, content: content);
      final current = state.valueOrNull ?? [];
      state = AsyncData([...current, msg]);
    } catch (_) {}
  }

  Future<void> refresh() => _load();

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }
}
