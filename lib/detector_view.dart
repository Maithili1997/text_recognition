import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:text_recognition/camera_view.dart';

import 'gallery_view.dart';

enum DetectorViewMode { liveFeed, gallery }

class DetectorView extends StatefulWidget {

  final CameraLensDirection initialCameraLensDirection;   // whether to start it front/back
  final Function(CameraLensDirection direction)? onCameraLensDirectionChanged;  // called when used switched between camera
  final Function()? onCameraFeedReady;  // called when camera finishes initializing
  final Function(InputImage inputImage) onImage;   // called when an images is ready to process by ML Kit
  final Function(DetectorViewMode mode)? onDetectorViewModeChanged;  // called when mode(live/gallery) toggles
  final DetectorViewMode initialDetectionMode;  //start either in camera mode gallery mode

  const DetectorView({
    super.key,

    this.initialCameraLensDirection = CameraLensDirection.back,
    this.onCameraLensDirectionChanged,
    this.onCameraFeedReady,
    required this.onImage,
     this.onDetectorViewModeChanged,
     this.initialDetectionMode = DetectorViewMode.liveFeed
  });

  @override
  State<DetectorView> createState() => _DetectorViewState();
}

class _DetectorViewState extends State<DetectorView> {

  late DetectorViewMode _mode;

  @override
  void initState() {
    _mode = widget.initialDetectionMode;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return  _mode == DetectorViewMode.liveFeed ?
    CameraView(

      initialCameraLensDirection: widget.initialCameraLensDirection,
      onCameraFeedReady: widget.onCameraFeedReady,
      onCameraLensDirectionChanged: widget.onCameraLensDirectionChanged,
      onImage: widget.onImage,
      onDetectorViewModeChanged:_onDetectorViewModeChanged,
    )
        :
        GalleryView(onDetectorViewModeChanged: _onDetectorViewModeChanged, onImage: widget.onImage,);
  }


  void _onDetectorViewModeChanged() {
    if (_mode == DetectorViewMode.liveFeed) {
      _mode = DetectorViewMode.gallery;
    } else {
      _mode = DetectorViewMode.liveFeed;
    }
    if (widget.onDetectorViewModeChanged != null) {
      widget.onDetectorViewModeChanged!(_mode);
    }
    setState(() {});
  }
}
