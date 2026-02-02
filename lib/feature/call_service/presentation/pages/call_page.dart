import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flyweis_agora_app/const.dart';
import '../controllers/call_controller.dart';

class CallPage extends StatelessWidget {
  const CallPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CallController controller = Get.put(CallController());

    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (!controller.isInitialized.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Stack(
          children: [
            /// ================= FULLSCREEN VIDEO =================
            Obx(() {
              if (controller.remoteUsers.isEmpty &&
                  !controller.isSwapped.value) {
                return const Center(
                  child: Text(
                    "Waiting for others...",
                    style: TextStyle(color: Colors.white54),
                  ),
                );
              }

              /// LOCAL FULLSCREEN
              if (controller.isSwapped.value) {
                return Positioned.fill(
                  child: GestureDetector(
                    onDoubleTap: controller.toggleSwap,
                    child: AgoraVideoView(
                      controller: VideoViewController(
                        rtcEngine: controller.engine!,
                        canvas: const VideoCanvas(uid: 0),
                      ),
                    ),
                  ),
                );
              }

              /// REMOTE FULLSCREEN
              return Positioned.fill(
                child: GestureDetector(
                  onDoubleTap: controller.toggleSwap,
                  child: AgoraVideoView(
                    controller: VideoViewController.remote(
                      rtcEngine: controller.engine!,
                      canvas: VideoCanvas(uid: controller.remoteUsers.first),
                      connection: const RtcConnection(channelId: channelName),
                    ),
                  ),
                ),
              );
            }),

            /// ================= PIP VIDEO =================
            Obx(() {
              if (controller.remoteUsers.isEmpty &&
                  !controller.isSwapped.value) {
                return const SizedBox();
              }

              final bool showRemoteInPip = controller.isSwapped.value;

              return Positioned(
                left: controller.localVideoPosition.value.dx,
                top: controller.localVideoPosition.value.dy,
                child: GestureDetector(
                  onDoubleTap: controller.toggleSwap,
                  onPanUpdate: (details) {
                    final size = MediaQuery.of(context).size;

                    double dx =
                        controller.localVideoPosition.value.dx +
                        details.delta.dx;
                    double dy =
                        controller.localVideoPosition.value.dy +
                        details.delta.dy;

                    dx = dx.clamp(0, size.width - controller.pipWidth);
                    dy = dy.clamp(0, size.height - controller.pipHeight - 80);

                    controller.localVideoPosition.value = Offset(dx, dy);
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: controller.pipWidth,
                      height: controller.pipHeight,
                      child: showRemoteInPip
                          ? AgoraVideoView(
                              controller: VideoViewController.remote(
                                rtcEngine: controller.engine!,
                                canvas: VideoCanvas(
                                  uid: controller.remoteUsers.first,
                                ),
                                connection: const RtcConnection(
                                  channelId: channelName,
                                ),
                              ),
                            )
                          : AgoraVideoView(
                              controller: VideoViewController(
                                rtcEngine: controller.engine!,
                                canvas: const VideoCanvas(uid: 0),
                              ),
                            ),
                    ),
                  ),
                ),
              );
            }),

            /// ================= TOP BAR =================
            const Positioned(
              top: 40,
              left: 16,
              child: Text(
                "Agora Call",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            ),

            /// ================= CONTROLS =================
            Positioned(
              bottom: 30,
              left: 20,
              right: 20,
              child: _buildControls(controller),
            ),
            /// ================= CALL TIMER =================
Positioned(
  top: 40,
  left: 0,
  right: 0,
  child: Center(
    child: Obx(() {
      return Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          controller.formattedCallTime,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }),
  ),
),

          ],
        );
      }),
    );
  }


  /// ================= CONTROL WIDGET =================
  Widget _buildControls(CallController controller) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          /// MUTE
          Obx(
            () => _CallIcon(
              icon: controller.isMuted.value ? Icons.mic_off : Icons.mic,
              bgColor: controller.isMuted.value
                  ? Colors.red
                  : Colors.grey.shade800,
              onTap: controller.toggleMute,
            ),
          ),

          /// JOIN CALL (OPTIONAL)
          _CallIcon(
            icon: Icons.call,
            bgColor: Colors.green,
            onTap: () {
       controller.joinCall(channelName, token);
            },
          ),

          /// END CALL
          _CallIcon(
            icon: Icons.call_end,
            bgColor: Colors.red,
            onTap: controller.endCall,
          ),

          /// SWITCH CAMERA
          _CallIcon(
            icon: Icons.cameraswitch,
            bgColor: Colors.grey.shade800,
            onTap: controller.switchCamera,
          ),
        ],
      ),
    );
  }
}

/// ================= REUSABLE ICON =================
class _CallIcon extends StatelessWidget {
  final IconData icon;
  final Color bgColor;
  final VoidCallback onTap;

  const _CallIcon({
    required this.icon,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: CircleAvatar(
        radius: 26,
        backgroundColor: bgColor,
        child: Icon(icon, color: Colors.white, size: 26),
      ),
    );
  }
}
