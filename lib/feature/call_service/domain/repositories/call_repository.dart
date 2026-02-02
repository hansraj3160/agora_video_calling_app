import 'package:agora_rtc_engine/agora_rtc_engine.dart';

abstract class CallRepository {
  Future<void> initializeAgora();
  Future<void> joinChannel({required String channelName, required String token});
  Future<void> leaveChannel();
  Future<void> toggleMute(bool mute);
  Future<void> switchCamera(); 
  void setEventHandler({
    required Function(int uid) onUserJoined,
    required Function(int uid) onUserOffline,
  });

  RtcEngine get engine;
}