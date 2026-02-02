import 'dart:async';
import 'dart:ui';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flyweis_agora_app/const.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../domain/repositories/call_repository.dart';
import '../../data/repositories/call_repository_impl.dart';

class CallController extends GetxController {
  final CallRepository _callRepository = CallRepositoryImpl();
  RxBool isSwapped = false.obs;

  Rx<Offset> localVideoPosition = const Offset(16, 50).obs;
  var isInitialized = false.obs;
  RtcEngine? get engine => isInitialized.value ? _callRepository.engine : null;
  final double pipWidth = 110;
  final double pipHeight = 160;

  final double padding = 16;
  // Observables
  var remoteUsers = <int>[].obs;
  var isMuted = false.obs;
  var isJoined = false.obs;
  RxInt callSeconds = 0.obs;
  Timer? _callTimer;

  /// START TIMER
  void startCallTimer() {
    _callTimer?.cancel();
    callSeconds.value = 0;

    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      callSeconds.value++;
    });
  }

  /// STOP TIMER
  void stopCallTimer() {
    _callTimer?.cancel();
    _callTimer = null;
    callSeconds.value = 0;
  }

  /// FORMAT TIME → HH:MM:SS
  String get formattedCallTime {
    final int hours = callSeconds.value ~/ 3600;
    final int minutes = (callSeconds.value % 3600) ~/ 60;
    final int seconds = callSeconds.value % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  void onInit() {
    super.onInit();
    _initAgora();
  }

  void toggleSwap() {
    isSwapped.value = !isSwapped.value;
  }

  Future<void> _initAgora() async {
    // Permissions check
    await [Permission.microphone, Permission.camera].request();

    await _callRepository.initializeAgora();

    _callRepository.setEventHandler(
      onUserJoined: (uid) {
        debugPrint(
          "REMOTE 👇 USER JOINED: $uid",
        );
        remoteUsers.add(uid);
      },
      onUserOffline: (uid) {
    remoteUsers.remove(uid);

    if (remoteUsers.isEmpty) {
      stopCallTimer();

      /// UI-safe delay
      Future.delayed(const Duration(milliseconds: 300), () {
        if (Get.key.currentState?.canPop() ?? false) {
          Get.back();
        }
      });
    }
  },
    );
    isInitialized.value = true;
    debugPrint(" 👇 Joining Channel Now...👇");
    await joinCall(channelName, token);
  }

  void updateLocalVideoPosition(Offset dragOffset, Size screenSize) {

    double dx = dragOffset.dx.clamp(
      padding,
      screenSize.width - pipWidth - padding,
    );

    double dy = dragOffset.dy.clamp(
      padding,
      screenSize.height - pipHeight - padding,
    );

    // 🧲 Decide nearest horizontal side
    final bool snapLeft = dx < screenSize.width / 2;

    final double finalDx = snapLeft
        ? padding
        : screenSize.width - pipWidth - padding;

    localVideoPosition.value = Offset(finalDx, dy);
  }

  Future<void> joinCall(String channel, String token) async {
    await _callRepository.joinChannel(channelName: channel, token: token);
    isJoined.value = true;

  startCallTimer();
  }

  Future<void> endCall() async {
      stopCallTimer();
    await _callRepository.leaveChannel();
    remoteUsers.clear();
    isJoined.value = false;
   if (Get.isRegistered<CallController>()) {
  if (Get.key.currentState?.canPop() ?? false) {
    Get.back();
  }
}

  }

  void toggleMute() {
    isMuted.value = !isMuted.value;
    _callRepository.toggleMute(isMuted.value);
  }

  void switchCamera() {
    _callRepository.switchCamera();
  }
}
