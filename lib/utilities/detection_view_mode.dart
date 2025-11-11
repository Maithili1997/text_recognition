import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:text_recognition/controller/live_camera_controller.dart';
import '../controller/detector_controller.dart';

class DetectionViewModeToggle extends StatelessWidget {
  final Color backgroundColor;
  final Widget child;
  const DetectionViewModeToggle({
    super.key,
    required this.backgroundColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final detectorProvider = context.read<DetectorController>();
    final liveCameraProvider = context.read<LiveCameraController>();
    return Positioned(
      bottom: 8,
      left: 8,
      child: SizedBox(
        height: 50.0,
        width: 50.0,
        child: FloatingActionButton(
          heroTag: Object(),
          onPressed: () {
            detectorProvider.toggleMode(liveCameraProvider);
          },
          backgroundColor: backgroundColor,
          child: child,
        ),
      ),
    );
  }
}
