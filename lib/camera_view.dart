import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:text_recognition/utilities/detection_view_mode.dart';
import 'controller/live_camera_controller.dart';
import 'package:camera/camera.dart';

class CameraView extends StatelessWidget {
  const CameraView({super.key});

  @override
  Widget build(BuildContext context) {
    final liveController = context.watch<LiveCameraController>();

    if (!liveController.isCameraInitialized ||
        liveController.controller == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(liveController.controller!),
          DetectionViewModeToggle(
            backgroundColor: Colors.white,
            child: Icon(Icons.photo_library_outlined, size: 25),
          ),
        ],
      ),
    );
  }
}
