import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../../../../const.dart';
import '../../domain/repositories/call_repository.dart';

class CallRepositoryImpl implements CallRepository {
  late RtcEngine _engine;

  @override
  Future<void> initializeAgora() async {
    _engine = createAgoraRtcEngine();
    await _engine.initialize(const RtcEngineContext(
      appId: appId,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ));
    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _engine.enableVideo();
    await _engine.startPreview();
  }

  @override
  void setEventHandler({
    required Function(int uid) onUserJoined,
    required Function(int uid) onUserOffline,
  }) {
    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
          onUserJoined(remoteUid);
        },
        onUserOffline: (RtcConnection connection, int remoteUid, UserOfflineReasonType reason) {
          onUserOffline(remoteUid);
        },
      ),
    );
  }

  @override
  Future<void> joinChannel({required String channelName, required String token}) async {
    await _engine.joinChannel(
      token: token,
      channelId: channelName,
      uid: 0,
      options: const ChannelMediaOptions(),
    );
  }

  @override
  Future<void> leaveChannel() async {
    await _engine.leaveChannel();
  }
  
  @override
  Future<void> toggleMute(bool mute) async {
     await _engine.muteLocalAudioStream(mute);
  }
  
  @override
  Future<void> switchCamera() async {
    await _engine.switchCamera();
  }
  @override
  RtcEngine get engine => _engine;
}