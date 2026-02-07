import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/ai_remote_datasource.dart';
import '../../data/models/ai_models.dart';
import '../../data/repositories/ai_repository_impl.dart';

final aiRemoteDatasourceProvider = Provider<AiRemoteDatasource>((ref) {
  return AiRemoteDatasource(ref.watch(dioClientProvider));
});

final aiRepositoryProvider = Provider<AiRepository>((ref) {
  return AiRepository(ref.watch(aiRemoteDatasourceProvider));
});

final transcriptionProvider = FutureProvider.family<List<TranscriptionEntry>, String>((ref, meetingId) {
  return ref.watch(aiRepositoryProvider).getTranscription(meetingId);
});

final aiSummaryProvider = FutureProvider.family<AiSummary, String>((ref, meetingId) {
  return ref.watch(aiRepositoryProvider).getSummary(meetingId);
});

final highlightsProvider = FutureProvider.family<List<Highlight>, String>((ref, meetingId) {
  return ref.watch(aiRepositoryProvider).getHighlights(meetingId);
});

final engagementProvider = FutureProvider.family<EngagementData, String>((ref, meetingId) {
  return ref.watch(aiRepositoryProvider).getEngagement(meetingId);
});

final copilotMessagesProvider = StateNotifierProvider.family<CopilotNotifier, List<CopilotMessage>, String>((ref, meetingId) {
  return CopilotNotifier(ref.watch(aiRepositoryProvider), meetingId);
});

class CopilotNotifier extends StateNotifier<List<CopilotMessage>> {
  final AiRepository _repo;
  final String _meetingId;

  CopilotNotifier(this._repo, this._meetingId) : super([]) {
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    try {
      state = await _repo.getCopilotHistory(_meetingId);
    } catch (_) {}
  }

  Future<void> sendMessage(String text) async {
    final userMsg = CopilotMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      role: 'user',
      content: text,
      timestamp: DateTime.now(),
    );
    state = [...state, userMsg];
    try {
      final response = await _repo.sendCopilotMessage(_meetingId, text);
      state = [...state, response];
    } catch (e) {
      final errMsg = CopilotMessage(
        id: '${DateTime.now().millisecondsSinceEpoch}_err',
        role: 'assistant',
        content: 'Sorry, I encountered an error. Please try again.',
        timestamp: DateTime.now(),
      );
      state = [...state, errMsg];
    }
  }
}
