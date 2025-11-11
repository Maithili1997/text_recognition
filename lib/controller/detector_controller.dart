import 'package:flutter/material.dart';
import 'live_camera_controller.dart';

enum DetectorViewMode { liveFeed, gallery }

class DetectorController extends ChangeNotifier {
  DetectorViewMode mode = DetectorViewMode.liveFeed;

  Future<void> toggleMode(LiveCameraController liveCameraController) async {
    if (mode == DetectorViewMode.liveFeed) {
      await liveCameraController.stopLiveFeed();
      mode = DetectorViewMode.gallery;
    } else {
      await liveCameraController.startLiveFeed();
      mode = DetectorViewMode.liveFeed;
    }
    notifyListeners();
  }
}
