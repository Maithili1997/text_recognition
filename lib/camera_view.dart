import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraView extends StatefulWidget {

  final CameraLensDirection initialCameraLensDirection;
  final Function(InputImage inputImage) onImage;
  final VoidCallback? onDetectorViewModeChanged;
  final VoidCallback? onCameraFeedReady;
  final Function(CameraLensDirection direction)? onCameraLensDirectionChanged;
  const CameraView({
    super.key,

    this.initialCameraLensDirection = CameraLensDirection.back,
    this.onCameraFeedReady,
    this.onCameraLensDirectionChanged,
    this.onDetectorViewModeChanged,
    required this.onImage,
  });

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? controller;
  static List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  int _cameraIndex = -1;

  @override
  void initState() {
    super.initState();

    _initialize();
  }

  void _initialize() async {
    try {
      // camera permission
      await Permission.camera.request();
      if (!await Permission.camera.isGranted) {
        debugPrint('Camera permission denied');
        return;
      }

      // fetch all available camera. find the index of the camera matching initialCameraLensDirection.
      if (_cameras.isEmpty) {
        _cameras = await availableCameras();
      }
      for (var i = 0; i < _cameras.length; i++) {
        if (_cameras[i].lensDirection == widget.initialCameraLensDirection) {
          _cameraIndex = i;
          break;
        }
      }

      // if found, start live feed.
      if (_cameraIndex != -1) {
        await startLiveFeed();
      } else {
        debugPrint("No camera found with desired lens direction");
      }
    } catch (e) {
      debugPrint("Camera initialization error: $e");
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // show loader until camera is loading.
    if (!_isCameraInitialized || controller == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          CameraPreview(controller!),   // display camera feed
          detectionViewModeToggle(),
        ],
      ),
    );
  }

  Future<void> startLiveFeed() async {

    // configure camera
    final camera = _cameras[_cameraIndex];
    controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21 // for android
          : ImageFormatGroup.bgra8888, // for ios
    );

    try {


      await controller!.initialize(); //initialize camera feed

      if (!mounted) return;

      setState(() {
        _isCameraInitialized = true;
      });

      // sending each frame to process camera image
      controller?.startImageStream(_processCameraImage).then((value) {
        if (widget.onCameraFeedReady != null) {
          widget.onCameraFeedReady!();
        }
        if (widget.onCameraLensDirectionChanged != null) {
          widget.onCameraLensDirectionChanged!(camera.lensDirection);
        }
      });
      setState(() {});
    } on CameraException catch (e) {
      debugPrint('Camera error: ${e.code} - ${e.description}');
    }
  }

  // each frame is converted into an ML Kit–compatible InputImage
  void _processCameraImage(CameraImage image) {
    try {
      final inputImage = _inputImageFromCameraImage(image);
      if (inputImage == null) return;
      widget.onImage(inputImage); //send image to recognizer
    } catch (e) {
      debugPrint("Error while processing camera image: $e");
    }
  }

  final _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    if (controller == null) return null;

    // for get image rotation
    final camera = _cameras[_cameraIndex];
    final sensorOrientation = camera.sensorOrientation;

    InputImageRotation? rotation;

    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else if (Platform.isAndroid) {
      var rotationCompensation =
          _orientations[controller?.value.deviceOrientation];
      if (rotationCompensation == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        rotationCompensation =
            (sensorOrientation + rotationCompensation) % 360; // front facing
      } else {
        rotationCompensation =
            (sensorOrientation + rotationCompensation + 360) %
            360; // back facing
      }

      rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
      if (rotation == null) {
        debugPrint('Invalid rotation: $rotationCompensation');
        return null;
      }
    }
    // if(rotation == null) return null ;

    // get image format
    final format = InputImageFormatValue.fromRawValue(image.format.raw);

    // validate format depending on platform
    if (format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888)) {
      return null;
    }

    // if (image.planes.length != 1) return null;
    final plane = image.planes.first;

    // compose InputImage using bytes
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation!, // used only in Android
        format: format, // used only in ios
        bytesPerRow: plane.bytesPerRow, // used only ios
      ),
    );
  }


  Widget detectionViewModeToggle() => Positioned(
    bottom: 8,
    left: 8,
    child: SizedBox(
      height: 50.0,
      width: 50.0,
      child: FloatingActionButton(
        heroTag: Object(),
        onPressed: widget.onDetectorViewModeChanged,
        backgroundColor: Colors.white,
        child: Icon(
          Icons.photo_library_outlined,
          size: 25,
        ),
      ),
    ),
  );
}


