import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:text_recognition/controller/process_image_controller.dart';

class LiveCameraController extends ChangeNotifier {
  final ProcessImageController imageController;
  CameraController? controller;
  List<CameraDescription> cameras = [];
  int cameraIndex = -1;

  bool isCameraInitialized = false;
  bool isProcessing = false;
  String recognizedText = '';

  final textRecognizer = TextRecognizer();

  LiveCameraController(this.imageController) {
    initialize();
  }

  Future<void> initialize() async {
    await requestCameraPermission();
    await loadCameras();
    await startLiveFeed();
  }

  Future<void> requestCameraPermission() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      debugPrint('Camera permission denied');
      return;
    }
  }

  Future<void> loadCameras() async {
    cameras = await availableCameras();
    cameraIndex = cameras.indexWhere(
      (camera) => camera.lensDirection == CameraLensDirection.back,
    );
    if (cameraIndex == -1 && cameras.isNotEmpty) {
      cameraIndex = 0; // fallback
    }
  }

  Future<void> startLiveFeed() async {
    if (cameras.isEmpty || cameraIndex == -1) return;

    final camera = cameras[cameraIndex];
    controller = CameraController(
      camera,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );

    try {
      await controller!.initialize();
      isCameraInitialized = true;
      notifyListeners();

      controller!.startImageStream(processCameraImage);
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  void processCameraImage(CameraImage image) async {
    if (isProcessing) return;
    isProcessing = true;

    try {
      final inputImage = inputImageFromCameraImage(image);
      if (inputImage == null) {
        isProcessing = false;
        return;
      }

      imageController.processImage(inputImage);
    } catch (e) {
      debugPrint('Text recognition error: $e');
    } finally {
      isProcessing = false;
    }
  }

  InputImage? inputImageFromCameraImage(CameraImage image) {
    if (controller == null) return null;
    final camera = cameras[cameraIndex];
    final sensorOrientation = camera.sensorOrientation;

    final orientations = {
      DeviceOrientation.portraitUp: 0,
      DeviceOrientation.landscapeLeft: 90,
      DeviceOrientation.portraitDown: 180,
      DeviceOrientation.landscapeRight: 270,
    };

    var rotationCompensation =
        orientations[controller?.value.deviceOrientation];
    if (rotationCompensation == null) return null;

    if (camera.lensDirection == CameraLensDirection.front) {
      rotationCompensation = (sensorOrientation + rotationCompensation) % 360;
    } else {
      rotationCompensation =
          (sensorOrientation + rotationCompensation + 360) % 360;
    }

    final rotation = InputImageRotationValue.fromRawValue(rotationCompensation);
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (rotation == null || format == null) return null;

    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  Future<void> switchCamera() async {
    if (cameras.length < 2) return;
    cameraIndex = (cameraIndex + 1) % cameras.length;
    await controller?.stopImageStream();
    await controller?.dispose();
    isCameraInitialized = false;
    notifyListeners();
    await startLiveFeed();
  }

  Future<void> stopLiveFeed() async {
    try {
      await controller?.stopImageStream();
      await controller?.dispose();
    } catch (e) {
      debugPrint('Error stopping camera: $e');
    } finally {
      controller = null;
      isCameraInitialized = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    controller?.dispose();
    textRecognizer.close();
    super.dispose();
  }
}
