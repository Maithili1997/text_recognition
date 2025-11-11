import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:text_recognition/camera_view.dart';
import 'controller/detector_controller.dart';
import 'gallery_view.dart';

class DetectorView extends StatefulWidget {
  const DetectorView({super.key});

  @override
  State<DetectorView> createState() => _DetectorViewState();
}

class _DetectorViewState extends State<DetectorView> {
  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DetectorController>();

    return controller.mode == DetectorViewMode.liveFeed
        ? CameraView()
        : GalleryView();
  }
}
