import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livekit_client/livekit_client.dart';

class LiveKitState {
  final Room? room;
  final LocalParticipant? localParticipant;
  final List<RemoteParticipant> remoteParticipants;
  final bool isMicEnabled;
  final bool isCameraEnabled;
  final bool isScreenSharing;
  final bool isConnected;
  final bool isRecording;
  final String? activeSpeakerId;

  const LiveKitState({
    this.room,
    this.localParticipant,
    this.remoteParticipants = const [],
    this.isMicEnabled = true,
    this.isCameraEnabled = true,
    this.isScreenSharing = false,
    this.isConnected = false,
    this.isRecording = false,
    this.activeSpeakerId,
  });

  LiveKitState copyWith({
    Room? room,
    LocalParticipant? localParticipant,
    List<RemoteParticipant>? remoteParticipants,
    bool? isMicEnabled,
    bool? isCameraEnabled,
    bool? isScreenSharing,
    bool? isConnected,
    bool? isRecording,
    String? activeSpeakerId,
  }) => LiveKitState(
    room: room ?? this.room,
    localParticipant: localParticipant ?? this.localParticipant,
    remoteParticipants: remoteParticipants ?? this.remoteParticipants,
    isMicEnabled: isMicEnabled ?? this.isMicEnabled,
    isCameraEnabled: isCameraEnabled ?? this.isCameraEnabled,
    isScreenSharing: isScreenSharing ?? this.isScreenSharing,
    isConnected: isConnected ?? this.isConnected,
    isRecording: isRecording ?? this.isRecording,
    activeSpeakerId: activeSpeakerId ?? this.activeSpeakerId,
  );

  int get participantCount => 1 + remoteParticipants.length;
}

final liveKitProvider = StateNotifierProvider.autoDispose<LiveKitNotifier, LiveKitState>((ref) {
  return LiveKitNotifier();
});

class LiveKitNotifier extends StateNotifier<LiveKitState> {
  EventsListener<RoomEvent>? _listener;

  LiveKitNotifier() : super(const LiveKitState());

  Future<void> connect({required String url, required String token}) async {
    final room = Room(
      roomOptions: const RoomOptions(
        adaptiveStream: true,
        dynacast: true,
        defaultAudioPublishOptions: AudioPublishOptions(
          dtx: true,
        ),
        defaultVideoPublishOptions: VideoPublishOptions(
          simulcast: true,
        ),
      ),
    );

    _listener = room.createListener();
    _setupListeners();

    await room.connect(url, token);

    state = state.copyWith(
      room: room,
      localParticipant: room.localParticipant,
      remoteParticipants: room.remoteParticipants.values.toList(),
      isConnected: true,
      isMicEnabled: room.localParticipant?.isMicrophoneEnabled() ?? true,
      isCameraEnabled: room.localParticipant?.isCameraEnabled() ?? true,
    );
  }

  void _setupListeners() {
    _listener?.on<ParticipantConnectedEvent>((event) {
      _updateParticipants();
    });
    _listener?.on<ParticipantDisconnectedEvent>((event) {
      _updateParticipants();
    });
    _listener?.on<TrackPublishedEvent>((event) {
      _updateParticipants();
    });
    _listener?.on<TrackUnpublishedEvent>((event) {
      _updateParticipants();
    });
    _listener?.on<TrackMutedEvent>((event) {
      _updateParticipants();
    });
    _listener?.on<TrackUnmutedEvent>((event) {
      _updateParticipants();
    });
    _listener?.on<ActiveSpeakersChangedEvent>((event) {
      final speakers = event.speakers;
      final activeSpeaker = speakers.isNotEmpty ? speakers.first.identity : null;
      state = state.copyWith(activeSpeakerId: activeSpeaker);
    });
    _listener?.on<RoomDisconnectedEvent>((event) {
      state = state.copyWith(isConnected: false);
    });
  }

  void _updateParticipants() {
    if (state.room == null) return;
    state = state.copyWith(
      remoteParticipants: state.room!.remoteParticipants.values.toList(),
    );
  }

  Future<void> toggleMicrophone() async {
    await state.localParticipant?.setMicrophoneEnabled(!state.isMicEnabled);
    state = state.copyWith(isMicEnabled: !state.isMicEnabled);
  }

  Future<void> toggleCamera() async {
    await state.localParticipant?.setCameraEnabled(!state.isCameraEnabled);
    state = state.copyWith(isCameraEnabled: !state.isCameraEnabled);
  }

  Future<void> toggleScreenShare() async {
    await state.localParticipant?.setScreenShareEnabled(!state.isScreenSharing);
    state = state.copyWith(isScreenSharing: !state.isScreenSharing);
  }

  Future<void> switchCamera() async {
    final videoTrack = state.localParticipant?.videoTrackPublications.firstOrNull?.track;
    if (videoTrack is LocalVideoTrack) {
      // Not supported via simple API - would need CameraCapturer
    }
  }

  Future<void> disconnect() async {
    _listener?.dispose();
    await state.room?.disconnect();
    state = const LiveKitState();
  }

  @override
  void dispose() {
    _listener?.dispose();
    state.room?.disconnect();
    super.dispose();
  }
}
