import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../data/datasources/meeting_remote_datasource.dart';
import '../../data/repositories/meeting_repository_impl.dart';
import '../../../dashboard/data/models/meeting_model.dart';

final meetingRemoteDatasourceProvider = Provider<MeetingRemoteDatasource>((ref) {
  return MeetingRemoteDatasource(ref.watch(dioClientProvider));
});

final meetingRepositoryProvider = Provider<MeetingRepository>((ref) {
  return MeetingRepository(ref.watch(meetingRemoteDatasourceProvider));
});

final meetingDetailProvider = FutureProvider.family<MeetingModel, String>((ref, id) {
  return ref.watch(meetingRepositoryProvider).getMeeting(id);
});

final livekitTokenProvider = FutureProvider.family<String, String>((ref, meetingId) {
  return ref.watch(meetingRepositoryProvider).getLivekitToken(meetingId);
});
